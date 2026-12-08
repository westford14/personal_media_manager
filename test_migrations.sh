
#!/usr/bin/env bash

set -Eeuo pipefail

DATABASE_URL="${DATABASE_URL:-}"
MIGRATION_DIR="./migrations"
RESET=false
SKIP_DOCKER=false

# Logging
info() {
    printf '\033[0;34m[INFO]\033[0m %s\n' "$*"
}

success() {
    printf '\033[0;32m[SUCCESS]\033[0m %s\n' "$*"
}

error() {
    printf '\033[0;31m[ERROR]\033[0m %s\n' "$*" >&2
}

usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Options:
  -d, --database-url URL  PostgreSQL connection string
  -m, --migration-dir DIR Migration directory (default: ./migrations)
  -r, --reset              Roll back all migrations before applying
  -s, --skip-docker        Do not start PostgreSQL with Docker Compose
  -h, --help               Show this help message

Environment:
  DATABASE_URL             PostgreSQL connection string

Examples:
  $0
  $0 --reset
  $0 --database-url "postgres://app:secret@localhost:5432/media_manager?sslmode=disable"
EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -d|--database-url)
            [[ $# -ge 2 && -n "$2" ]] || {
                error "Missing database URL"
                exit 1
            }
            DATABASE_URL="$2"
            shift 2
            ;;
        -m|--migration-dir)
            [[ $# -ge 2 && -n "$2" ]] || {
                error "Missing migration directory"
                exit 1
            }
            MIGRATION_DIR="$2"
            shift 2
            ;;
        -r|--reset)
            RESET=true
            shift
            ;;
        -s|--skip-docker)
            SKIP_DOCKER=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            error "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

# Validate prerequisites
if [[ -z "$DATABASE_URL" ]]; then
    error "DATABASE_URL is not set."
    error "Set it in your environment or use --database-url."
    exit 1
fi

if [[ ! -d "$MIGRATION_DIR" ]]; then
    error "Migration directory not found: $MIGRATION_DIR"
    exit 1
fi

for command in docker goose; do
    if ! command -v "$command" >/dev/null 2>&1; then
        error "Required command not found: $command"
        exit 1
    fi
done

# Run a command with a descriptive heading
run_step() {
    local description="$1"
    shift

    info "$description"
    "$@"
    success "$description"
}

# Start PostgreSQL
if [[ "$SKIP_DOCKER" == false ]]; then
    run_step "Starting PostgreSQL" docker compose up -d postgres

    info "Waiting for PostgreSQL to become healthy..."

    for attempt in {1..30}; do
        if docker compose exec -T postgres \
            pg_isready >/dev/null 2>&1; then
            success "PostgreSQL is ready"
            break
        fi

        if [[ "$attempt" -eq 30 ]]; then
            error "PostgreSQL did not become ready in time"
            exit 1
        fi

        sleep 2
    done
fi

run_step "Validating migration files" \
    goose -dir "$MIGRATION_DIR" validate

if [[ "$RESET" == true ]]; then
    run_step "Rolling back all migrations" \
        goose -dir "$MIGRATION_DIR" postgres "$DATABASE_URL" down-to 0
fi

run_step "Applying migrations" \
    goose -dir "$MIGRATION_DIR" postgres "$DATABASE_URL" up

run_step "Checking migration status" \
    goose -dir "$MIGRATION_DIR" postgres "$DATABASE_URL" status

success "Migration test completed successfully"
