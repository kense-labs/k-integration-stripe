---- MODULE Contract ----
\* sync: 2910d4f497b696ae6eafff9b00ff9404aa0342f9
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2910d4f
\* anchor accepted: verification/model.k:5@2910d4f
\* anchor post: verification/model.k:5@2910d4f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,4}
Observed == {2,4}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2910d4f
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
