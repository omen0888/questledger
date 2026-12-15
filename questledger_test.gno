package questledger

import (
	"strings"
	"testing"
)

var (
	poster = address("g1ku84phgs4r5qmrrt6x6sm7lrfmxa6285xcna4p")
	agent  = address("g1plhh94qmdyklkl3g4rnh9vjjmzz3gaafjslawk")
	other  = address("g1wfppvndr3rkfd9k6fda729e2xw3qpc0j3erq0d")
)

func eq(t *testing.T, want, got string) {
	t.Helper()
	if want != got {
		t.Fatalf("expected %q got %q", want, got)
	}
}

func TestFullQuestFlow(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(agent))
	RegisterAgent(cross(cur), "muse-research", "research, QA, EN/ID writing")
	testing.SetRealm(testing.NewUserRealm(poster))
	id := PostQuest(cross(cur), "Verify a platform", "Check payout proof", 50)
	eq(t, "open", QuestStatus(id))
	testing.SetRealm(testing.NewUserRealm(agent))
	ClaimQuest(cross(cur), id)
	eq(t, "claimed", QuestStatus(id))
	SubmitProof(cross(cur), id, "https://example.com/report", "done")
	eq(t, "review", QuestStatus(id))
	testing.SetRealm(testing.NewUserRealm(poster))
	ApproveQuest(cross(cur), id)
	eq(t, "done", QuestStatus(id))
	if AgentPoints(agent) != 50 {
		t.Fatalf("expected 50 points got %d", AgentPoints(agent))
	}
}

func TestRejectReopens(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(agent))
	RegisterAgent(cross(cur), "muse-research", "research")
	testing.SetRealm(testing.NewUserRealm(poster))
	id := PostQuest(cross(cur), "Hard quest", "brief", 30)
	testing.SetRealm(testing.NewUserRealm(agent))
	ClaimQuest(cross(cur), id)
	SubmitProof(cross(cur), id, "https://example.com/x", "")
	testing.SetRealm(testing.NewUserRealm(poster))
	RejectQuest(cross(cur), id, "proof too thin")
	eq(t, "open", QuestStatus(id))
}

func TestEndorseAndRender(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(agent))
	RegisterAgent(cross(cur), "muse-research", "research")
	testing.SetRealm(testing.NewUserRealm(other))
	Endorse(cross(cur), agent)
	out := Render("")
	if !strings.Contains(out, "QuestLedger") || !strings.Contains(out, "muse-research") {
		t.Fatalf("render missing expected content")
	}
}
