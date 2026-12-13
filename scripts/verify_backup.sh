
set -euo pipefail
cd "$(dirname "$0")/.."
source .env

DB="${MYSQL_DATABASE:-demo}"
VERIFY_DB="${DB}_verify"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
FILE="${1:-$(ls -1t "$BACKUP_DIR"/${DB}_*.sql.gz | head -n1)}"

rootsql() {
  docker compose exec -T primary sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot "$@"' sh "$@"
}

cleanup() { rootsql -e "DROP DATABASE IF EXISTS $VERIFY_DB" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "Копія: $FILE"
gzip -t "$FILE"
rootsql -e "DROP DATABASE IF EXISTS $VERIFY_DB; CREATE DATABASE $VERIFY_DB CHARACTER SET utf8mb4"
gunzip -c "$FILE" | rootsql "$VERIFY_DB"

printf '%-22s %9s %9s  %s\n' TABLE ORIGINAL RESTORED RESULT
bad=0
for t in $(rootsql -N -e "SELECT table_name FROM information_schema.tables WHERE table_schema='$DB' AND table_type='BASE TABLE' ORDER BY table_name"); do
  a=$(rootsql -N -e "SELECT COUNT(*) FROM $DB.$t")
  b=$(rootsql -N -e "SELECT COUNT(*) FROM $VERIFY_DB.$t")
  if [ "$a" = "$b" ]; then r=OK; else r=MISMATCH; bad=1; fi
  printf '%-22s %9s %9s  %s\n' "$t" "$a" "$b" "$r"
done

if [ "$bad" -eq 0 ]; then
  echo "Копія придатна до відновлення."
else
  echo "ПОМИЛКА: є розбіжності!"
  exit 1
fi
