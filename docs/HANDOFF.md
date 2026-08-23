# Sema Handoff

## Start Here

1. `AGENTS.md`와 `docs/agent-harness.md`를 읽는다.
2. `jj status`로 기존 변경과 현재 change를 확인한다.
3. `docs/development-stages.md`, `docs/status.md`, `docs/roadmap.md`, `docs/architecture.md`를 읽는다.
4. `docs/retirement.md`와 완료된 `docs/milestones/0044-repository-retirement/spec.md`의 read-only boundary를 고정한다.
5. focused validation 뒤 `scripts/check.sh`로 닫는다.

## Current Baseline

- 저장소 이름과 제품 방향은 Sema로 확정했다.
- `agent-harness-v1`과 GPT-5.6 baseline을 적용했다.
- new match와 backfill을 함께 다루는 초기 architecture boundary를 문서화했다.
- 구현 baseline은 Go 단일 프로세스와 인메모리 상태다.
- 한 cycle은 서로 ticket이 겹치지 않는 여러 match를 `ProposalBatch`로 반환한다.
- 대표 workload는 2:2부터 50:50까지의 team match와 총원 100명의 duo/squad battle royale이다.
- `internal/domain`, `internal/planner`, `internal/coordinator`에 P0 Go vertical slice가 구현되어 있다.
- planner는 greedy cover와 anchored search로 admissible candidate graph를 만들고 backfill-first, oldest wait-priority service, quality ordering으로 deterministic disjoint batch를 선택한다. coordinator는 revision CAS와 fixed-TTL reservation/assignment를 소유한다.
- role/skill quality는 versioned wait relaxation에 따라 best-known candidate를 비교하며 unmatched ticket에는 stable reason이 남는다.
- assignment는 외부 consumer의 complete/cancel/fail acknowledgment와 backfill roster CAS evidence를 idempotent하게 기록한다.
- `internal/engine`이 ingestion부터 terminal assignment까지 transport-neutral application boundary를 제공한다.
- 첫 integration은 같은 process의 `internal/engine` direct call이며 producer replay, synchronous acknowledgment, single-replica contract를 사용한다.
- full engine benchmark와 expiry/concurrency/restart fixture가 runtime evidence를 제공한다.
- coordinator의 player ownership index가 queue-wide duplicate scan 없이 active ticket uniqueness를 유지한다.
- canonical policy fingerprint와 content-aware proposal ID가 replay identity를 실제 rule content에 연결한다.
- process-local policy catalog가 explicit registration 뒤 version-only planning을 제공한다.
- offline simulation이 policy/scenario 순서와 무관한 canonical comparison report를 만든다.
- `cmd/sema-lab`이 2:2부터 50:50, 100-player battle royale, backfill/no-match와 objective fixture를 실행하고 ticket/player coverage 및 search evidence를 출력한다.
- P6 evaluation이 seeded synthetic snapshot, coverage basis points, oldest unmatched wait와 12-ticket exhaustive new-match oracle를 제공한다.
- P23 evaluation이 12 match ticket/2 backfill/2 team 이하의 모든 admissible disjoint batch를 열거해 planner의 coverage/wait/per-match quality Pareto relation과 dominating witness를 제공한다.
- P24 planner가 candidate budget을 명시하지 않은 같은 small boundary에서 ticket-set alternatives와 Pareto subset repair를 사용하며 128-seed differential corpus가 모두 frontier equivalent임을 검증한다.
- P25 planner가 각 match/backfill demand의 priority age를 계산하고 backfill tier 안에서 oldest eligible wait를 rank utility보다 먼저 service한다. sustained fresh-arrival fixture는 configured 30초 경계에서 오래된 pair와 priority evidence를 고정한다.
- P26 backfill이 optional roster-versioned team aggregate와 incoming placement의 resulting skill/role/latency를 평가하고 exhaustive frontier 및 stale reserve fixture가 같은 freshness contract를 검증한다.
- P27 reusable discovery index가 party/skill/role/latency partition을 canonical age order로 merge해 96-ticket matrix와 10K queue에서 linear oldest-prefix와 exact-equivalent window를 만든다. per-plan build는 하지 않고 stateful owner 연결을 productization entry에 둔다.
- P28 conformance matrix가 planner의 multi-proposal/backfill fuzz, discovery exact-equivalence fuzz, exhaustive frontier, fairness와 freshness fixture를 하나의 matcher V0 exit gate로 묶는다.
- P29 adapter-neutral repository가 tenant-scoped resource CAS, operation idempotency receipt와 redacted audit를 한 atomic commit으로 정의한다.
- shared repository conformance와 in-memory adapter가 same-version competition, multi-resource atomicity, duplicate operation과 reopen replay를 실행한다.
- service resource model이 repository-versioned immutable planning snapshot과 stale candidate-index fence를 제공하고 ADR 0016이 authority/failure/retention을 고정한다.
- V0 journal은 read-only import source이며 legacy HTTP operation은 새 target resource에 명시적으로 mapping하고 in-place rewrite하지 않는다.
- persistent file reference adapter가 같은 conformance와 commit 전/후 subprocess crash/reopen fixture를 통과한다.
- 공통 sequential/contended CAS workload는 full-state file rewrite가 production storage에 부적합함을 보여주며 PostgreSQL primary authority를 첫 target으로 권장한다.
- ADR 0017이 PostgreSQL primary를 durable authority로 채택하고 stateless service replica를 허용하며 Redis를 baseline에서 제외한다.
- `internal/repository/postgres`가 explicit schema migration, resource CAS, ordered scope version과 atomic operation/audit receipt를 구현한다.
- Docker-isolated PostgreSQL gate가 공통 conformance와 separate-pool ordered commit을 실제 database에서 검증한다.
- `internal/targetapi`의 stable `/v1`과 `/v0alpha2` compatibility alias가 provider-neutral principal/permission, tenant isolation과 strict transport validation을 같은 authority 위에 구현한다.
- target mutation은 `Idempotency-Key`를 요구하고 repository receipt를 resource validation보다 먼저 resolve해 후속 revision 뒤의 오래된 retry도 최초 결과로 수렴한다.
- target list/poll은 tenant/kind/filter/order와 repository version에 묶인 HMAC cursor를 사용하며 PostgreSQL composition fixture가 실제 create/get을 검증한다.
- provider-neutral OIDC adapter가 HTTPS discovery/JWKS, asymmetric signed JWT, exact issuer/audience/time, `sema_tenant`와 permission scope를 검증하고 invalid/provider-unavailable을 분리한다.
- `cmd/sema-service`가 PostgreSQL과 OIDC를 표준 authenticated runtime으로 조립하고 explicit external TLS owner, secret-only DSN/cursor key, bounded admission과 tenant-free readiness 없이는 listener를 열지 않는다.
- `cmd/sema-postgres-migrate`는 application startup과 분리된 pre-start schema migration을 제공하고 container는 OIDC HTTPS용 CA bundle을 포함한다. image와 Compose의 기본 entrypoint는 `sema-service`다.
- `cmd/sema-target-server`는 P30 command compatibility alias이고 `cmd/sema-server`는 V0 development/reference 및 optional import compatibility command다.
- `cmd/sema-conformance`가 provider에서 발급된 세 종류의 bearer token만 받아 health, 401/403, tenant isolation과 planning-to-assignment completion을 검증하며 credential acquisition은 deployment에 남긴다. P30 `cmd/sema-target-smoke`는 compatibility alias다.
- `cmd/sema-runtime-matrix`가 별도 pool의 두 replica에서 reservation single-winner, peer terminal agreement, replica restart와 PostgreSQL connection outage/readiness/recovery를 sanitized aggregate로 검증한다.
- PostgreSQL scope version을 transaction 시작에 atomic reserve해 concurrent lock-upgrade deadlock을 제거하고 same-tenant ordered commit을 보존한다.
- `cmd/sema-service-workload`가 32 concurrent request에서 3x100 ticket lifecycle을 3회 실행하며 64-request admission, 16/2 pool, 5초 deadline과 p95 750ms reference regression budget을 검증한다.
- 표준 runtime은 bounded route/status/failure metric과 redacted JSON trace를 제공하고 reference alert가 readiness, admission, dependency와 p95 regression을 runbook에 연결한다.
- `cmd/sema-postgres-recovery`가 native lifecycle checkpoint를 destructive restore한 뒤 exact authority, operation replay, terminal assignment와 복원 후 stateless API write를 검증한다.
- `p30-v0alpha2` legacy client/report가 첫 wire baseline이며 HTTPS gateway fixture가 external TLS termination 뒤 private listener를 실행한다.
- BackfillTicket target API는 ticket/roster freshness를 함께 전진시키고 exact cancel하며 같은 historical idempotency와 pagination contract를 사용한다.
- `demand_identity`와 `backfill_session_claim` resource가 Match/Backfill ID 충돌과 session별 active backfill 경쟁을 PostgreSQL transaction 하나로 직렬화한다.
- target Policy catalog가 tenant-scoped immutable version/content fingerprint를 PostgreSQL에 저장하고 authenticated create/get/list와 historical operation replay를 제공한다.
- target planning run이 exact repository version의 policy/demand snapshot을 먼저 commit하고 transaction 밖에서 matcher를 실행한 뒤 proposal/unmatched 전체를 atomic completion으로 기록한다.
- capture 뒤 interruption은 같은 client operation으로 저장된 snapshot부터 resume하며 completed result cursor는 unrelated queue ingress에 stale해지지 않는다.
- P7 discovery가 versioned oldest-fitting ticket window, 10K correctness, 10K/100K manual benchmark와 fuzz invariant를 제공한다.
- public `alpha.Compose`가 explicit public/internal copy boundary로 immutable composition을 제공한다.
- `examples/compose`가 `internal/` import 없이 alpha integration을 실행한다.
- alpha compatibility/migration gate와 versioned `sema-lab` binary/checksum release workflow가 준비되어 있다.
- `internal/durable`이 checksummed journal sync 뒤 성공을 반환하고 restart 때 reservation/assignment/idempotency를 replay한다.
- complete plan audit와 snapshot ID idempotency, torn-tail recovery, corruption refusal, fixed TTL과 single-writer lock이 P9 persistence authority를 고정한다.
- `cmd/sema-server`가 explicit `v0alpha1` DTO로 ingestion부터 assignment poll/ack까지 제공한다.
- HTTP server clock과 durable proposal ID lookup이 TTL manipulation과 forged placement를 service boundary에서 차단한다.
- `/metrics`, W3C request trace, liveness/readiness와 redacted paged V0 audit가 bounded operational evidence를 제공한다.
- `cmd/sema-ops-check`가 실제 HTTP lifecycle 부하, 완료 assignment restart replay와 incomplete journal tail 복구를 격리된 임시 runtime에서 검증한다.
- `Dockerfile`과 loopback-published Compose example이 non-root/read-only/capability-free PostgreSQL/OIDC 표준 runtime을 제공한다. V0 single-writer journal 운영 계약은 별도 compatibility runbook에 있다.
- reference container profile이 repeated service latency/recovery와 planner/engine/replay allocation budget을 검증하고 CI가 redacted aggregate history를 보존한다.
- ADR 0033은 HTTP `/v1`만 stable surface로 승인하고 Go `alpha`를 제외했다. migration/end-of-support와 stable release note gate를 연결했고 signed `v1.0.0` release와 tagged compatibility matrix를 검증했다.
- `cmd/sema-tui`가 실제 loopback HTTP lifecycle 위에서 empty queue로 시작하는 mixed-party arrival, proposal/reservation, concurrent game과 completion을 Unicode animation으로 보여준다.
- Flow snapshot과 ASCII/reduced-motion fallback이 terminal-independent self-check를 제공하며 demo timing은 production scheduler authority가 아니다.
- 기본 1,000명 closed population registry가 fixed party로 순차 유입되고 45초 game을 반복하며 hidden true skill 기반 승패 뒤 visible Elo rating을 갱신한다.
- completed party는 분산 cooldown 뒤 증가한 revision과 새 rating을 가진 동일 ticket으로 실제 HTTP 복귀하고 TUI는 lifecycle population, rating 분포와 최근 result를 표시한다.
- `cmd/sema-flow-report`가 같은 closed loop를 headless로 실행하고 player-weighted wait, assignment yield, match throughput, time-weighted queue saturation과 proposal quality를 versioned aggregate로 출력한다.
- Flow scheduler는 presentation frame과 logical clock을 분리하고 due ingress, batch reservation/confirmation, completion과 planning을 deterministic timestamp 순서로 처리한다.
- `sema.flow.measurement.v0alpha3`가 ingress arrival lag와 horizon backlog를 노출하며 frontend-owned game-capacity field를 포함하지 않는다.
- active game 수는 planning eligibility를 제한하지 않는다. Flow는 assignment confirm 이후 game/result/return을 synthetic하게 모사하고 TUI `MATCH LIFECYCLE` 패널에서 계속 보여준다.
- `cmd/sema-flow-matrix`가 seed 42/73/101과 planning upper bound 2/8/32를 비교하고 throughput, wait, queue와 quality min/median/max를 `sema.flow.capacity-matrix.v0alpha2`로 출력한다.
- wide Flow TUI는 `WAITING POOL | MATCH LIFECYCLE`, `AVERAGE QUEUE WAIT | RATING DENSITY`, `COMPLETED MATCHES | EVENT STREAM`의 세 행을 사용한다.
- trend는 player-weighted pre-confirm wait와 1500-centered whole-population rating density를 최근 512개의 10초 logical-time bucket으로 보여준다. 신규 bucket은 기존 열을 재투영하지 않고 값 그대로 왼쪽으로 이동시킨다.
- selected party row는 match별 marker/color를 공유해 hold와 horizontal departure를 거친 뒤 제거되며, 남은 waiting row는 frame 단위로 위로 접힌다. reduced-motion은 동일 final state를 즉시 적용한다.
- 새 lifecycle block은 같은 marker/color를 유지한 채 batch 순서대로 panel 상단에서 stagger되어 펼쳐지고, 기존 block은 드러난 row만큼 아래로 이동한다. 이 motion도 presentation-only이며 reduced-motion은 최종 배치를 즉시 표시한다.
- rating density는 exact 1500과 양쪽 25점 histogram에서 visible history의 대칭 Y축 범위를 고르고 최대 9개 band를 analytics panel 높이에 비례해 확장한다. 반복 row는 시각적 cell height이지 추가 rating data가 아니다.
- P18 global selector는 `MaxProposals`를 상한으로 사용하고 candidate/selection budget을 분리하며, best feasible batch와 rank utility/truncation evidence를 public alpha, HTTP DTO와 durable replay에 보존한다.
- Flow는 5v5 한 match 분량부터 partial batch를 계획하고 backlog가 있으면 기본 32-match upper bound까지 한 cycle에 반환한다. 400-player fixture는 한 cycle 32 proposals를 고정하고 1,000-player 정상상태 구간은 89.9 match/min을 기록했다.
- selector cardinality가 하나이면 anchored batch alternative를 생략하는 P20 fast path가 50v50, 100K queue와 engine 1,000-ticket을 기존 reference performance budget 안에 유지한다. multi-proposal 또는 backfill 경쟁 경로는 P18 candidate graph를 유지한다.
- `scripts/check.sh`가 Go format, vet, test, race detector, reference benchmark와 repository gate를 실행한다.
- repository identity는 `github.com/zrma/sema`이고 source는 Apache-2.0으로 공개한다.
- `alpha` 외 Go package는 `internal/`에 유지한다. public Go marker는 P26 roster-aware backfill migration을 반영한 `v0alpha5`이며 stable Go API는 제공하지 않는다. stable compatibility는 HTTP `/v1` wire에만 적용한다.
- production SLA, skill metric, role schema와 database failover/PITR 제품 계약은 아직 결정하지 않았다.
- publication class는 `public`이며 push 전 repository gate와 machine-local inventory gate를 모두 통과한다.

## Current Lifecycle

P0 foundation부터 P28 matcher V0 exit, P29 service productization entry, P30 authenticated service runtime, P31 service product readiness와 P32 Framework Contract Closure까지 세 단계가 모두 완료되었다. PostgreSQL primary가 durable authority이고 stateless service replica를 허용하며 Redis는 baseline에 없다. `sema-service`, image, Compose와 primary runbook은 같은 표준 runtime을 가리키고 V0 journal은 optional import 및 development/reference compatibility surface다. reference client, two-replica matrix, standard workload, bounded observability/reference alert와 native destructive recovery gate가 repository-owned evidence를 제공한다. HTTP `/v1` scope, repository maintainer ownership, 당시의 180일/2개 minor support policy와 signed `v1.0.0` release를 검증했다. 2026-08-23부로 저장소는 퇴역했고 지원되는 버전과 활성 milestone은 없다. 새 작업은 GitHub archive 해제, owner의 명시적 재개 결정, 새 milestone과 새 support/security policy 없이는 시작하지 않는다.

## Completion Rule

분석이나 patch 적용만으로 완료하지 않는다. acceptance에 대응하는 fixture/test와 전체 local gate를 통과하고 status/roadmap을 현재 상태에 맞춘다. push, tag, release, visibility 변경은 별도 권한 경계다.
