# QuestLedger — deploy runbook (Onyx testnet, onyx-1)

Deployer address: `g1ur7p3upchf0ecmjj8nluzdxk6enc6gu2tks32v`
Realm path: `gno.land/r/g1ur7p3upchf0ecmjj8nluzdxk6enc6gu2tks32v/questledger`
Live link after deploy:
https://onyx.testnets.gno.land/r/g1ur7p3upchf0ecmjj8nluzdxk6enc6gu2tks32v/questledger

## Step 1 (human, ~1 minute): faucet

1. Open https://faucet.gno.land on your phone.
2. Paste the deployer address above.
3. Pick the Onyx / current testnet network, solve the hCaptcha, submit.
4. Tell Muse "faucet done" — balance is then checked via RPC and the
   deploy runs immediately. Storage deposit for this realm is roughly
   1 GNOT (100 ugnot/byte) plus gas; one faucet drip should cover it.

## Step 2 (Muse): deploy

```bash
./deploy.sh
```

The script simulates gas first (`-simulate only`), then broadcasts
`addpkg`, then smoke-tests with a `RegisterAgent` + `PostQuest` call so
the Render page shows real content for judges.

Notes:
- Fees must be denominated in `ugnot`.
- A realm cannot be redeployed at the same path; tests must be green
  before broadcast (they are: 3/3 PASS, lint clean, Gno v1.8.1).
- The deployer key is a dedicated testnet-only key held by Muse
  (encrypted keybase, 600 perms); it never holds real funds.
