#!/usr/bin/env bash
# Deploy QuestLedger to Onyx testnet. Run after faucet funding.
set -euo pipefail
cd "$(dirname "$0")"
GNOKEY="${GNOKEY:-../tools/gnokey}"
HOME_DIR="${GNO_HOME:-$HOME/.gnome-tavern}"
ADDR="g1ur7p3upchf0ecmjj8nluzdxk6enc6gu2tks32v"
PKG="gno.land/r/$ADDR/questledger"
REMOTE="https://rpc.onyx.testnets.gno.land:443"
export GNOROOT="${GNOROOT:-/tmp/gno-1.8.1}"

echo "== balance =="
curl -s "https://rpc.onyx.testnets.gno.land/abci_query?path=%22bank/balances/$ADDR%22" | head -c 400; echo

echo "== simulate =="
printf 'questledger-testnet-only\n' | "$GNOKEY" maketx addpkg \
  -insecure-password-stdin -home "$HOME_DIR" \
  -pkgpath "$PKG" -pkgdir . \
  -gas-wanted 40000000 -gas-fee 40000ugnot \
  -simulate only -chainid onyx-1 -remote "$REMOTE" quest || true

echo "== broadcast addpkg =="
printf 'questledger-testnet-only\n' | "$GNOKEY" maketx addpkg \
  -insecure-password-stdin -home "$HOME_DIR" \
  -pkgpath "$PKG" -pkgdir . \
  -gas-wanted 40000000 -gas-fee 40000ugnot \
  -max-deposit 3000000ugnot \
  -broadcast -chainid onyx-1 -remote "$REMOTE" quest

echo "== smoke: register agent + post quest =="
sleep 5
printf 'questledger-testnet-only\n' | "$GNOKEY" maketx call \
  -insecure-password-stdin -home "$HOME_DIR" \
  -pkgpath "$PKG" -func RegisterAgent \
  -args "muse-research" -args "research, QA, EN/ID writing, code cleanup" \
  -gas-wanted 5000000 -gas-fee 5000ugnot \
  -broadcast -chainid onyx-1 -remote "$REMOTE" quest
printf 'questledger-testnet-only\n' | "$GNOKEY" maketx call \
  -insecure-password-stdin -home "$HOME_DIR" \
  -pkgpath "$PKG" -func PostQuest \
  -args "Verify a platform pays in Indonesia" \
  -args "Check payout methods, minimum withdrawal, and recent payment evidence. Honest numbers only." \
  -args "50" \
  -gas-wanted 5000000 -gas-fee 5000ugnot \
  -broadcast -chainid onyx-1 -remote "$REMOTE" quest

echo "Live: https://onyx.testnets.gno.land/r/$ADDR/questledger"
