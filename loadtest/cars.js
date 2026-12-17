// Лаба 2, завдання 2: тест навантаження для REST API /api/cars
//
// Один віртуальний користувач (VU) за ітерацію робить:
//   1 запис  — POST /api/cars (нова машина)
//   9 читань — GET список, GET щойно створеної машини, 7 x GET випадкових машин за id
// Фази: 2.5 хв наростання до N VU -> 5 хв рівне навантаження -> 2 хв спад.
//
// Запуск однією командою (з кореня проєкту):
//   BASE_URL=http://<alb-dns> VUS=60 LABEL=nocache ./loadtest/run.sh

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL;
const VUS = parseInt(__ENV.VUS || '60');
const LABEL = __ENV.LABEL || 'run';

const writes = new Counter('writes');
const reads = new Counter('reads');

export const options = {
  scenarios: {
    cars: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: [
        { duration: '2m30s', target: VUS }, // наростання (ramp-up)
        { duration: '5m', target: VUS },    // рівне навантаження (steady state)
        { duration: '2m', target: 0 },      // спад (ramp-down)
      ],
      gracefulRampDown: '20s',
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],   // < 1% помилок
    http_req_duration: ['p(95)<1000'], // p95 < 1 с
  },
  summaryTrendStats: ['avg', 'min', 'med', 'p(90)', 'p(95)', 'p(99)', 'max'],
};

const brands = ['Toyota', 'BMW', 'Audi', 'Honda', 'Ford', 'Skoda', 'Kia', 'Mazda'];
const models = ['Corolla', 'X5', 'A4', 'Civic', 'Focus', 'Octavia', 'Ceed', 'CX-5'];
const json = { headers: { 'Content-Type': 'application/json' } };

export function setup() {
  // Перевірка, що застосунок живий, перш ніж давати навантаження
  const res = http.get(`${BASE_URL}/api/cars`);
  if (res.status !== 200) throw new Error(`API недоступний: ${res.status}`);
}

export default function () {
  // 1) Запис
  const i = Math.floor(Math.random() * brands.length);
  const car = {
    brand: brands[i],
    model: models[i],
    year: 2000 + Math.floor(Math.random() * 26),
    price: 5000 + Math.floor(Math.random() * 60000),
  };
  const created = http.post(`${BASE_URL}/api/cars`, JSON.stringify(car), { ...json, tags: { name: 'POST /api/cars' } });
  writes.add(1);
  check(created, { 'POST 200': (r) => r.status === 200 });
  const newId = created.status === 200 ? created.json('id') : null;

  // 2) Список (найважче читання)
  const list = http.get(`${BASE_URL}/api/cars`, { tags: { name: 'GET /api/cars' } });
  reads.add(1);
  check(list, { 'list 200': (r) => r.status === 200 });

  // 3) Щойно створена машина
  if (newId) {
    const one = http.get(`${BASE_URL}/api/cars/${newId}`, { tags: { name: 'GET /api/cars/{id}' } });
    reads.add(1);
    check(one, { 'new car 200': (r) => r.status === 200 });
  }

  // 4) Ще 7 машин за id зі списку
  let ids = [];
  try { ids = list.json().map((c) => c.id); } catch (e) { ids = []; }
  for (let k = 0; k < 7 && ids.length > 0; k++) {
    const id = ids[Math.floor(Math.random() * ids.length)];
    const r = http.get(`${BASE_URL}/api/cars/${id}`, { tags: { name: 'GET /api/cars/{id}' } });
    reads.add(1);
    check(r, { 'by id 200': (x) => x.status === 200 });
  }

  sleep(1); // «час на роздуми» користувача
}

export function handleSummary(data) {
  const m = data.metrics;
  const d = m.http_req_duration.values;
  const out = {
    label: LABEL,
    vus: VUS,
    requests: m.http_reqs.values.count,
    rps: +m.http_reqs.values.rate.toFixed(1),
    writes: m.writes ? m.writes.values.count : 0,
    reads: m.reads ? m.reads.values.count : 0,
    error_rate_pct: +(m.http_req_failed.values.rate * 100).toFixed(3),
    p50_ms: +d.med.toFixed(1),
    p95_ms: +d['p(95)'].toFixed(1),
    p99_ms: +d['p(99)'].toFixed(1),
    max_ms: +d.max.toFixed(1),
  };
  return {
    [`loadtest/results/${LABEL}.json`]: JSON.stringify(out, null, 2),
    stdout: `\n===== ПІДСУМОК (${LABEL}) =====\n${JSON.stringify(out, null, 2)}\n`,
  };
}
