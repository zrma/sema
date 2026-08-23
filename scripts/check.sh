#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"

for required_file in \
  LICENSE \
  README.md \
  SECURITY.md \
  AGENTS.md \
  Dockerfile \
  .dockerignore \
  .github/workflows/release.yml \
  alpha/compose.go \
  alpha/types.go \
  cmd/sema-server/main.go \
  cmd/sema-service/main.go \
  cmd/sema-conformance/main.go \
  cmd/sema-healthcheck/main.go \
  cmd/sema-benchmark-gate/main.go \
  cmd/sema-ops-check/main.go \
  cmd/sema-postgres-migrate/main.go \
  cmd/sema-postgres-recovery/main.go \
  cmd/sema-runtime-matrix/main.go \
  cmd/sema-tui/main.go \
  cmd/sema-target-server/main.go \
  cmd/sema-target-smoke/main.go \
  cmd/sema-wire-fixture/main.go \
  cmd/sema-flow-report/main.go \
  cmd/sema-flow-matrix/main.go \
  deploy/compose.yaml \
  deploy/prometheus-rules.yaml \
  examples/compose/main.go \
  internal/api/v0alpha1/types.go \
  internal/api/v0alpha2/types.go \
  internal/httpapi/handler.go \
  internal/targetapi/handler.go \
  internal/targetruntime/handler.go \
  internal/observability/recorder.go \
  internal/operational/load.go \
  internal/performance/report.go \
  internal/repository/postgres/postgres.go \
  internal/repository/postgres/schema.sql \
  internal/postgresrecovery/recovery.go \
  internal/runtimevalidation/matrix.go \
  internal/serviceapp/app.go \
  internal/wireconformance/app.go \
  internal/wirefixture/app.go \
  internal/flow/simulator.go \
  internal/flowmatrix/matrix.go \
  internal/flowui/model.go \
  internal/league/population.go \
  docs/agent-harness.md \
  docs/remote-runtime.md \
  docs/HANDOFF.md \
  docs/status.md \
  docs/roadmap.md \
  docs/development-stages.md \
  docs/retirement.md \
  docs/architecture.md \
  docs/domain-model.md \
  docs/lifecycle.md \
  docs/reference-scenarios.md \
  docs/reference-workloads.md \
  docs/sema-lab.md \
  docs/workload-evaluation.md \
  docs/evaluation-baseline.md \
  docs/matcher-v0-exit.md \
  docs/matcher-conformance.md \
  docs/candidate-discovery.md \
  docs/public-api.md \
  docs/api-compatibility.md \
  docs/releasing.md \
  docs/release-notes.md \
  docs/durable-runtime.md \
  docs/service-api.md \
  docs/observability.md \
  docs/postgres-recovery.md \
  docs/wire-compatibility.md \
  docs/operational-validation.md \
  docs/operations-runbook.md \
  docs/v0-runtime.md \
  docs/performance-slo.md \
  docs/release-admission.md \
  docs/postgres-repository.md \
  docs/target-api.md \
  docs/wire-conformance.md \
  docs/oidc-authentication.md \
  docs/sema-flow.md \
  docs/sema-flow-measurement.md \
  docs/sema-flow-capacity-matrix.md \
  docs/policy-simulation.md \
  docs/runtime-validation.md \
  docs/runtime-failure-matrix.md \
  docs/decisions/0001-implementation-baseline.md \
  docs/decisions/0002-runtime-adapter-baseline.md \
  docs/decisions/0003-policy-identity.md \
  docs/decisions/0004-policy-catalog.md \
  docs/decisions/0005-integration-publication-baseline.md \
  docs/decisions/0006-product-development-sequence.md \
  docs/decisions/0007-evaluation-calibration-baseline.md \
  docs/decisions/0008-candidate-window-baseline.md \
  docs/decisions/0009-alpha-integration-release-baseline.md \
  docs/decisions/0010-durable-journal-baseline.md \
  docs/decisions/0011-http-service-baseline.md \
  docs/decisions/0012-observability-redaction-baseline.md \
  docs/decisions/0013-operational-validation-baseline.md \
  docs/decisions/0014-container-deployment-baseline.md \
  docs/decisions/0015-performance-release-gate.md \
  docs/decisions/0016-service-authority-contract.md \
  docs/decisions/0017-postgresql-authority-baseline.md \
  docs/decisions/0018-authenticated-target-api-boundary.md \
  docs/decisions/0019-demand-claim-authority.md \
  docs/decisions/0020-planning-run-state-machine.md \
  docs/decisions/0021-reservation-claim-and-replay-authority.md \
  docs/decisions/0022-assignment-delivery-and-acknowledgment.md \
  docs/decisions/0023-v0-read-only-import-boundary.md \
  docs/decisions/0024-postgresql-cutover-rehearsal.md \
  docs/decisions/0025-provider-neutral-oidc-authentication.md \
  docs/decisions/0026-authenticated-remote-runtime.md \
  docs/decisions/0027-standalone-product-scope.md \
  docs/decisions/0028-standard-service-runtime.md \
  docs/decisions/0029-standard-service-resource-profile.md \
  docs/decisions/0030-standard-service-observability.md \
  docs/decisions/0031-standard-service-recovery.md \
  docs/decisions/0032-stable-admission-deferred.md \
  docs/decisions/0033-stable-service-wire-contract.md \
  internal/wireconformance/testdata/p30-v0alpha2.json \
  docs/migrations/v0alpha1-to-v0alpha2.md \
  docs/migrations/v0alpha2-to-v0alpha3.md \
  docs/migrations/v0alpha3-to-v0alpha4.md \
  docs/migrations/v0alpha4-to-v0alpha5.md \
  docs/migrations/v0alpha2-to-v1.md \
  docs/REPO_MANIFEST.yaml \
  docs/milestones/0001-foundation/spec.md \
  docs/milestones/0001-foundation/decisions.md \
  docs/milestones/0002-objective-policy/spec.md \
  docs/milestones/0002-objective-policy/policy.md \
  docs/milestones/0003-assignment-lifecycle/spec.md \
  docs/milestones/0004-application-runtime/spec.md \
  docs/milestones/0005-runtime-adapter/spec.md \
  docs/milestones/0006-runtime-validation/spec.md \
  docs/milestones/0007-demand-index/spec.md \
  docs/milestones/0008-policy-identity/spec.md \
  docs/milestones/0009-policy-catalog/spec.md \
  docs/milestones/0010-policy-simulation/spec.md \
  docs/milestones/0011-integration-decision/spec.md \
  docs/milestones/0012-sema-lab/spec.md \
  docs/milestones/0013-workload-evaluation/spec.md \
  docs/milestones/0014-candidate-discovery/spec.md \
  docs/milestones/0015-public-integration/spec.md \
  docs/milestones/0016-durable-runtime/spec.md \
  docs/milestones/0017-http-service/spec.md \
  docs/milestones/0018-observability/spec.md \
  docs/milestones/0019-operational-validation/spec.md \
  docs/milestones/0020-container-operations/spec.md \
  docs/milestones/0021-performance-release-gate/spec.md \
  docs/milestones/0022-sema-flow/spec.md \
  docs/milestones/0023-population-simulation/spec.md \
  docs/milestones/0024-flow-measurement/spec.md \
  docs/milestones/0025-discrete-event-scheduler/spec.md \
  docs/milestones/0026-capacity-matrix/spec.md \
  docs/milestones/0027-unbounded-game-simulation/spec.md \
  docs/milestones/0028-flow-trend-panels/spec.md \
  docs/milestones/0029-global-proposal-batch-optimization/spec.md \
  docs/milestones/0030-flow-batch-admission/spec.md \
  docs/milestones/0031-single-select-performance/spec.md \
  docs/milestones/0032-flow-lifecycle-entry-motion/spec.md \
  docs/milestones/0033-flow-rating-density-scaling/spec.md \
  docs/milestones/0034-batch-quality-frontier/spec.md \
  docs/milestones/0035-small-queue-pareto-planning/spec.md \
  docs/milestones/0036-queue-fairness-starvation/spec.md \
  docs/milestones/0037-backfill-quality-context/spec.md \
  docs/milestones/0038-indexed-candidate-discovery/spec.md \
  docs/milestones/0039-matcher-v0-exit/spec.md \
  docs/milestones/0040-service-productization-entry/spec.md \
  docs/milestones/0041-authenticated-service-runtime/spec.md \
  docs/milestones/0042-service-product-readiness/spec.md \
  docs/milestones/0043-framework-contract-closure/spec.md \
  docs/milestones/0044-repository-retirement/spec.md \
  scripts/build-release.sh \
  scripts/check-container.sh \
  scripts/check-postgres.sh \
  scripts/check-performance.sh \
  scripts/check-wire-compatibility-matrix.sh \
  scripts/check-wire-compatibility-release.sh \
  scripts/check-release-admission.sh \
  scripts/check-release-build.sh \
  scripts/check-release-notes.sh \
  go.mod \
  go.sum; do
  [ -s "$required_file" ] || {
    printf 'repository check failed: missing or empty %s\n' "$required_file" >&2
    exit 1
  }
done

grep -Fxq 'module github.com/zrma/sema' go.mod || {
  printf 'repository check failed: canonical Go module identity is missing\n' >&2
  exit 1
}

grep -Fxq 'go 1.26.0' go.mod && grep -Fq '"go_version":"1.26.0"' scripts/check-performance.sh || {
  printf 'repository check failed: target profile Go version must match go.mod\n' >&2
  exit 1
}

grep -Fq 'Apache License' LICENSE || {
  printf 'repository check failed: Apache-2.0 license text is missing\n' >&2
  exit 1
}

grep -Fxq '  class: public' docs/REPO_MANIFEST.yaml || {
  printf 'repository check failed: manifest publication class must be public\n' >&2
  exit 1
}

grep -Fxq 'development_phase: retired' docs/REPO_MANIFEST.yaml &&
  grep -Fxq '  supported_versions: []' docs/REPO_MANIFEST.yaml &&
  grep -Fq 'No versions are supported' README.md &&
  grep -Fq 'No versions are supported.' SECURITY.md || {
  printf 'repository check failed: retirement state is inconsistent\n' >&2
  exit 1
}

if scripts/check-release-admission.sh v1.0.0 >/dev/null 2>&1; then
  printf 'repository check failed: retired repository must block release admission\n' >&2
  exit 1
fi

scripts/check-agent-harness-interface.sh
scripts/check-publication-boundary.py --self-test

grep -Fq '# Created by https://www.toptal.com/developers/gitignore/api/' .gitignore || {
  printf 'repository check failed: .gitignore is not sourced from gitignore.io\n' >&2
  exit 1
}

git check-ignore -q .env || {
  printf 'repository check failed: local environment files are not ignored\n' >&2
  exit 1
}

if grep -R -n -F '"github.com/zrma/sema/internal/' examples; then
  printf 'repository check failed: public examples must not import internal packages\n' >&2
  exit 1
fi

sh -n scripts/build-release.sh scripts/check-container.sh scripts/check-postgres.sh scripts/check-performance.sh scripts/check-wire-compatibility-matrix.sh scripts/check-wire-compatibility-release.sh scripts/check-release-admission.sh scripts/check-release-build.sh scripts/check-release-notes.sh

grep -Eq '^FROM golang:[^ ]+@sha256:[0-9a-f]{64} AS build$' Dockerfile || {
  printf 'repository check failed: container builder must use an exact digest\n' >&2
  exit 1
}

grep -Fq '127.0.0.1:8080:8080' deploy/compose.yaml &&
  grep -Fq 'SEMA_TLS_TERMINATION: external' deploy/compose.yaml || {
  printf 'repository check failed: standard deployment must bind host loopback and declare external TLS ownership\n' >&2
  exit 1
}

unformatted=$(find . -type f -name '*.go' -not -path './vendor/*' -exec gofmt -l {} +)
if [ -n "$unformatted" ]; then
  printf 'repository check failed: unformatted Go files\n%s\n' "$unformatted" >&2
  exit 1
fi

go mod tidy -diff
go vet ./...
go test ./...
go test -race ./...
go run ./cmd/sema-lab -list >/dev/null
go run ./cmd/sema-lab team-2v2-mixed >/dev/null
go run ./cmd/sema-lab -format json battle-royale-duo >/dev/null
go run ./cmd/sema-lab -format json diagnostic-bounded-quality-gap diagnostic-candidate-window-gap synthetic-5v5-seeded-queue >/dev/null
go run ./cmd/sema-lab -format json batch-frontier-mixed-party-backfill diagnostic-batch-frontier-gap >/dev/null
go run ./examples/compose >/dev/null
go run ./cmd/sema-server -version >/dev/null
go run ./cmd/sema-service -version >/dev/null
go run ./cmd/sema-conformance -version >/dev/null
go run ./cmd/sema-wire-fixture -version >/dev/null
go run ./cmd/sema-healthcheck -version >/dev/null
go run ./cmd/sema-benchmark-gate -version >/dev/null
go run ./cmd/sema-ops-check -cycles 1 -tickets-per-cycle 20 -concurrency 4 -timeout 30s >/dev/null
go run ./cmd/sema-postgres-migrate -version >/dev/null
go run ./cmd/sema-runtime-matrix -version >/dev/null
go run ./cmd/sema-service-workload -version >/dev/null
go run ./cmd/sema-tui -version >/dev/null
go run ./cmd/sema-target-server -version >/dev/null
go run ./cmd/sema-target-smoke -version >/dev/null
go run ./cmd/sema-tui -snapshot -population 40 -game-duration 20s -steps 80 -width 100 -height 32 >/dev/null
go run ./cmd/sema-flow-report -version >/dev/null
go run ./cmd/sema-flow-report -duration 60s -population 40 -game-duration 20s -max-return-delay 10s -format json >/dev/null
go run ./cmd/sema-flow-matrix -duration 3s -population 40 -seeds 42,43 -batches 1,2 -parallel 2 -game-duration 20s -arrival-interval 100ms -planning-interval 1s -max-return-delay 10s -format json >/dev/null
scripts/check-wire-compatibility-matrix.sh --self-test
scripts/check-wire-compatibility-release.sh --self-test
scripts/check-release-notes.sh v1.0.0
scripts/check-release-build.sh
go test ./internal/discovery -run '^$' -bench '^Benchmark(BuildIndex|WindowSelectionReuse)$' -benchtime=1x
go test ./internal/planner -run '^$' -bench '^BenchmarkPlan' -benchtime=1x
go test ./internal/engine -run '^$' -bench '^BenchmarkEngine' -benchtime=1x
go test ./internal/durable -run '^$' -bench '^BenchmarkOpenReplay$' -benchtime=1x

printf 'sema repository checks passed\n'
