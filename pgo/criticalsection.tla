----------------------- MODULE criticalsection ------------------------
EXTENDS Integers, Sequences

(* --mpcal criticalsection {
    define {
        \* IDs dos dois processos
        P_ID == 1
        Q_ID == 2
    }

    \* Mapping macro para abstrair o acesso à variável compartilhada 'turn'
    mapping macro SharedTurn {
        read {
            yield $variable;
        }
        write {
            yield $value;
        }
    }

    \* Archetype que define o comportamento de ambos os nós (P e Q)
    archetype Node(ref turn, myId, peerId)
    variable isEndless;
    {
        loop: while (TRUE) {
            \* Seção Não-Crítica (NCS) embutida no fluxo
            ncs0: with (x \in {0, 1}) {
                isEndless := x;
            };
            ncs1: if (isEndless = 1) {
                ncs2: while (TRUE) {
                    ncs3: skip;
                };
            };

            \* Protocolo de entrada na Seção Crítica
            enter: await turn = myId;
            
            \* Seção Crítica
            cs: skip;

            \* Protocolo de saída: passa o turno para o outro processo
            exit: turn := peerId;
        };
    }

    variables
        turn = 1;

    \* Instanciação dos processos ligando o recurso 'turn' à mapping macro
    fair process (P = P_ID) == instance Node(ref turn, P_ID, Q_ID)
    	mapping turn via SharedTurn;

    fair process (Q = Q_ID) == instance Node(ref turn, Q_ID, P_ID)
	mapping turn via SharedTurn;

}


\* BEGIN PLUSCAL TRANSLATION
--algorithm criticalsection {
  variables turn = 1;
  define{
    P_ID == 1
    Q_ID == 2
  }
  
  process (P = P_ID)
    variables isEndless; myId = P_ID; peerId = Q_ID;
  {
    loop:
      if (TRUE) {
        goto ncs0;
      } else {
        goto Done;
      };
    ncs0:
      with (x \in {0, 1}) {
        isEndless := x;
        goto ncs1;
      };
    ncs1:
      if ((isEndless) = (1)) {
        goto ncs2;
      } else {
        goto enter;
      };
    ncs2:
      if (TRUE) {
        goto ncs3;
      } else {
        goto enter;
      };
    ncs3:
      skip;
      goto ncs2;
    enter:
      with (yielded_turn1 = turn) {
        await (yielded_turn1) = (myId);
        goto cs;
      };
    cs:
      skip;
      goto exit;
    exit:
      with (value1 = peerId) {
        turn := value1;
        goto loop;
      };
  }
  
  process (Q = Q_ID)
    variables isEndless0; myId0 = Q_ID; peerId0 = P_ID;
  {
    loop:
      if (TRUE) {
        goto ncs0;
      } else {
        goto Done;
      };
    ncs0:
      with (x \in {0, 1}) {
        isEndless0 := x;
        goto ncs1;
      };
    ncs1:
      if ((isEndless0) = (1)) {
        goto ncs2;
      } else {
        goto enter;
      };
    ncs2:
      if (TRUE) {
        goto ncs3;
      } else {
        goto enter;
      };
    ncs3:
      skip;
      goto ncs2;
    enter:
      with (yielded_turn00 = turn) {
        await (yielded_turn00) = (myId0);
        goto cs;
      };
    cs:
      skip;
      goto exit;
    exit:
      with (value00 = peerId0) {
        turn := value00;
        goto loop;
      };
  }
}

\* END PLUSCAL TRANSLATION

*)

\* BEGIN TRANSLATION
\* Label loop of process P at line 72 col 7 changed to loop_
\* Label ncs0 of process P at line 78 col 12 changed to ncs0_
\* Label ncs1 of process P at line 83 col 7 changed to ncs1_
\* Label ncs2 of process P at line 89 col 7 changed to ncs2_
\* Label ncs3 of process P at line 95 col 7 changed to ncs3_
\* Label enter of process P at line 98 col 12 changed to enter_
\* Label cs of process P at line 103 col 7 changed to cs_
\* Label exit of process P at line 106 col 12 changed to exit_
CONSTANT defaultInitValue
VARIABLES turn, pc

(* define statement *)
P_ID == 1
Q_ID == 2

VARIABLES isEndless, myId, peerId, isEndless0, myId0, peerId0

vars == << turn, pc, isEndless, myId, peerId, isEndless0, myId0, peerId0 >>

ProcSet == {P_ID} \cup {Q_ID}

Init == (* Global variables *)
        /\ turn = 1
        (* Process P *)
        /\ isEndless = defaultInitValue
        /\ myId = P_ID
        /\ peerId = Q_ID
        (* Process Q *)
        /\ isEndless0 = defaultInitValue
        /\ myId0 = Q_ID
        /\ peerId0 = P_ID
        /\ pc = [self \in ProcSet |-> CASE self = P_ID -> "loop_"
                                        [] self = Q_ID -> "loop"]

loop_ == /\ pc[P_ID] = "loop_"
         /\ IF TRUE
               THEN /\ pc' = [pc EXCEPT ![P_ID] = "ncs0_"]
               ELSE /\ pc' = [pc EXCEPT ![P_ID] = "Done"]
         /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                         peerId0 >>

ncs0_ == /\ pc[P_ID] = "ncs0_"
         /\ \E x \in {0, 1}:
              /\ isEndless' = x
              /\ pc' = [pc EXCEPT ![P_ID] = "ncs1_"]
         /\ UNCHANGED << turn, myId, peerId, isEndless0, myId0, peerId0 >>

ncs1_ == /\ pc[P_ID] = "ncs1_"
         /\ IF (isEndless) = (1)
               THEN /\ pc' = [pc EXCEPT ![P_ID] = "ncs2_"]
               ELSE /\ pc' = [pc EXCEPT ![P_ID] = "enter_"]
         /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                         peerId0 >>

ncs2_ == /\ pc[P_ID] = "ncs2_"
         /\ IF TRUE
               THEN /\ pc' = [pc EXCEPT ![P_ID] = "ncs3_"]
               ELSE /\ pc' = [pc EXCEPT ![P_ID] = "enter_"]
         /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                         peerId0 >>

ncs3_ == /\ pc[P_ID] = "ncs3_"
         /\ TRUE
         /\ pc' = [pc EXCEPT ![P_ID] = "ncs2_"]
         /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                         peerId0 >>

enter_ == /\ pc[P_ID] = "enter_"
          /\ LET yielded_turn1 == turn IN
               /\ (yielded_turn1) = (myId)
               /\ pc' = [pc EXCEPT ![P_ID] = "cs_"]
          /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                          peerId0 >>

cs_ == /\ pc[P_ID] = "cs_"
       /\ TRUE
       /\ pc' = [pc EXCEPT ![P_ID] = "exit_"]
       /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                       peerId0 >>

exit_ == /\ pc[P_ID] = "exit_"
         /\ LET value1 == peerId IN
              /\ turn' = value1
              /\ pc' = [pc EXCEPT ![P_ID] = "loop_"]
         /\ UNCHANGED << isEndless, myId, peerId, isEndless0, myId0, peerId0 >>

P == loop_ \/ ncs0_ \/ ncs1_ \/ ncs2_ \/ ncs3_ \/ enter_ \/ cs_ \/ exit_

loop == /\ pc[Q_ID] = "loop"
        /\ IF TRUE
              THEN /\ pc' = [pc EXCEPT ![Q_ID] = "ncs0"]
              ELSE /\ pc' = [pc EXCEPT ![Q_ID] = "Done"]
        /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                        peerId0 >>

ncs0 == /\ pc[Q_ID] = "ncs0"
        /\ \E x \in {0, 1}:
             /\ isEndless0' = x
             /\ pc' = [pc EXCEPT ![Q_ID] = "ncs1"]
        /\ UNCHANGED << turn, isEndless, myId, peerId, myId0, peerId0 >>

ncs1 == /\ pc[Q_ID] = "ncs1"
        /\ IF (isEndless0) = (1)
              THEN /\ pc' = [pc EXCEPT ![Q_ID] = "ncs2"]
              ELSE /\ pc' = [pc EXCEPT ![Q_ID] = "enter"]
        /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                        peerId0 >>

ncs2 == /\ pc[Q_ID] = "ncs2"
        /\ IF TRUE
              THEN /\ pc' = [pc EXCEPT ![Q_ID] = "ncs3"]
              ELSE /\ pc' = [pc EXCEPT ![Q_ID] = "enter"]
        /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                        peerId0 >>

ncs3 == /\ pc[Q_ID] = "ncs3"
        /\ TRUE
        /\ pc' = [pc EXCEPT ![Q_ID] = "ncs2"]
        /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                        peerId0 >>

enter == /\ pc[Q_ID] = "enter"
         /\ LET yielded_turn00 == turn IN
              /\ (yielded_turn00) = (myId0)
              /\ pc' = [pc EXCEPT ![Q_ID] = "cs"]
         /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                         peerId0 >>

cs == /\ pc[Q_ID] = "cs"
      /\ TRUE
      /\ pc' = [pc EXCEPT ![Q_ID] = "exit"]
      /\ UNCHANGED << turn, isEndless, myId, peerId, isEndless0, myId0, 
                      peerId0 >>

exit == /\ pc[Q_ID] = "exit"
        /\ LET value00 == peerId0 IN
             /\ turn' = value00
             /\ pc' = [pc EXCEPT ![Q_ID] = "loop"]
        /\ UNCHANGED << isEndless, myId, peerId, isEndless0, myId0, peerId0 >>

Q == loop \/ ncs0 \/ ncs1 \/ ncs2 \/ ncs3 \/ enter \/ cs \/ exit

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == P \/ Q
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* Invariants

MutualExclusion == ~(pc[P_ID] = "cs_" /\ pc[Q_ID] = "cs")

NoDeadlock ==
    /\ pc[1] = "enter_"
    /\ pc[2] = "enter"
    ~>
    \/ pc[1] = "cs_"
    \/ pc[2] = "cs"

============================================================================= 
