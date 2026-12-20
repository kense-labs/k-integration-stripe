---- MODULE Contract ----
\* sync: bd47a1bc5da8284feb2f8cf9a13a5f1713945672
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@bd47a1b
\* anchor accepted: verification/model.k:5@bd47a1b
\* anchor post: verification/model.k:5@bd47a1b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,4}
Observed == {2,4}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@bd47a1b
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
