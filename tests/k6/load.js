// k6 run -e BASE=http://<INGRESS_IP> tests/k6/load.js
import http from 'k6/http';
import { check, sleep } from 'k6';
export const options = {
  stages: [{ duration: '1m', target: 20 }, { duration: '3m', target: 50 }, { duration: '1m', target: 0 }],
  thresholds: { http_req_failed: ['rate<0.01'], http_req_duration: ['p(95)<800'] },
};
export default function () {
  const r = http.get(`${__ENV.BASE}/productpage`);
  check(r, { 'status 200': (x) => x.status === 200 });
  sleep(1);
}
