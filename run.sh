corepack enable; pnpm install --frozen-lockfile > /tmp/i.log 2>&1 || { tail -20 /tmp/i.log; exit 1; }
rc=0; pnpm --filter web-fragments run build > /tmp/b.log 2>&1 || { tail -30 /tmp/b.log; rc=1; }
cd packages/web-fragments
case $SHARD in
0) pnpm types:check 2>&1 | tail -15 || rc=1; pnpm test:unit 2>&1 | tail -40 || rc=1; (cd ../..; pnpm exec prettier --check .changeset/endpoint-origin-warning.md packages/web-fragments/src/gateway docs/src/pages/documentation/gateway.md) || rc=1; pnpm test:gateway 2>&1 | tail -15 || rc=1;;
*) P=true; [ $SHARD = 2 ] && P=false; pnpm -C test/playground exec playwright install --with-deps chromium > /tmp/p.log 2>&1 || tail /tmp/p.log; PIERCING=$P pnpm -C test/playground test --project=chromium 2>&1 | tail -25 || rc=1;;
esac; exit $rc
