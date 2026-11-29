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
    process (P = P_ID) == instance Node(ref turn, P_ID, Q_ID)
        mapping turn via SharedTurn;

    process (Q = Q_ID) == instance Node(ref turn, Q_ID, P_ID)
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
\* END TRANSLATION

============================================================================= 
