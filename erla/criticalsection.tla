----------------------- MODULE criticalsection ---------------------
EXTENDS Naturals, Sequences, TLC, FiniteSets

(* --algorithm criticalsection

variables queues = [id \in NodeSet |-> <<>>];

define
    PID_P == 1
    PID_Q == 2
    NodeSet == {PID_P, PID_Q}
end define;

fair process node \in NodeSet
variables
    hasTurn = (self = PID_P);
    msg = "";
    peer = IF self = PID_P THEN PID_Q ELSE PID_P;
begin

    loop:
    while (TRUE) do

        \* Recebe do ambiente a decisão sobre a NCS.
        \* O ambiente deve enviar "finite" ou "endless".
        ncs:
        receive(msg);

        if (msg = "endless") then
            ncsEndless:
            while (TRUE) do
                ncsSpin:
                skip;
            end while;
        else
            assert(msg = "finite");
        end if;

        \* Aguarda o recebimento do token, caso não o possua.
        enter:
        if (hasTurn = FALSE) then
            waitMsg:
            receive(msg);
            assert(msg = "token");
            hasTurn := TRUE;
        else
            skip;
        end if;

        \* Seção crítica.
        cs:
        skip;

        \* Libera o token para o outro processo.
        exit:
        hasTurn := FALSE;
        send("token", peer);

    end while;

end process;

end algorithm;

*)
\* BEGIN TRANSLATION (chksum(pcal) = "325b61a" /\ chksum(tla) = "f46c75da")
VARIABLES queues, pc

(* define statement *)
PID_P == 1
PID_Q == 2
NodeSet == {PID_P, PID_Q}

VARIABLES hasTurn, msg, peer

vars == << queues, pc, hasTurn, msg, peer >>

ProcSet == (NodeSet)

Init == (* Global variables *)
        /\ queues = [id \in NodeSet |-> <<>>]
        (* Process node *)
        /\ hasTurn = [self \in NodeSet |-> (self = PID_P)]
        /\ msg = [self \in NodeSet |-> ""]
        /\ peer = [self \in NodeSet |-> IF self = PID_P THEN PID_Q ELSE PID_P]
        /\ pc = [self \in ProcSet |-> "loop"]

loop(self) == /\ pc[self] = "loop"
              /\ pc' = [pc EXCEPT ![self] = "ncs"]
              /\ UNCHANGED << queues, hasTurn, msg, peer >>

ncs(self) == /\ pc[self] = "ncs"
             /\ TRUE
             /\ pc' = [pc EXCEPT ![self] = "enter"]
             /\ UNCHANGED << queues, hasTurn, msg, peer >>

enter(self) == /\ pc[self] = "enter"
               /\ IF (hasTurn[self] = FALSE)
                     THEN /\ pc' = [pc EXCEPT ![self] = "waitMsg"]
                     ELSE /\ TRUE
                          /\ pc' = [pc EXCEPT ![self] = "cs"]
               /\ UNCHANGED << queues, hasTurn, msg, peer >>

waitMsg(self) == /\ pc[self] = "waitMsg"
                 /\ Len(queues[self]) > 0 
                 /\ msg' = [msg EXCEPT ![self] = Head(queues[self])]
                 /\ queues' = [queues EXCEPT ![self] =  Tail(queues[self]) ]
                 /\ Assert(msg'[self] = "token", 
                           "Failure of assertion at line 29, column 13.")
                 /\ hasTurn' = [hasTurn EXCEPT ![self] = TRUE]
                 /\ pc' = [pc EXCEPT ![self] = "cs"]
                 /\ peer' = peer

cs(self) == /\ pc[self] = "cs"
            /\ TRUE
            /\ pc' = [pc EXCEPT ![self] = "exit"]
            /\ UNCHANGED << queues, hasTurn, msg, peer >>

exit(self) == /\ pc[self] = "exit"
              /\ hasTurn' = [hasTurn EXCEPT ![self] = FALSE]
              /\ \/ /\ queues' = [queues EXCEPT ![peer[self]] =  Append(queues[peer[self]], "token")]
                 \/ /\ TRUE
                    /\ UNCHANGED queues
              /\ pc' = [pc EXCEPT ![self] = "loop"]
              /\ UNCHANGED << msg, peer >>

node(self) == loop(self) \/ ncs(self) \/ enter(self) \/ waitMsg(self)
                 \/ cs(self) \/ exit(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in NodeSet: node(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in NodeSet : WF_vars(node(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

MutualExclusion == ~(pc[1] = "cs" /\ pc[2] = "cs")

NoDeadlock ==
    /\ pc[PID_P] = "waitMsg"
    /\ pc[PID_Q] = "waitMsg"
    ~>
    \/ pc[PID_P] = "cs"
    \/ pc[PID_Q] = "cs"

=============================================================================
