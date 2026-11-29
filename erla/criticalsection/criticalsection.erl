-module(criticalsection).
-export[process_node/1, start_process_node/1].
-include_lib("stdlib/include/assert.hrl").
-define(IS_TEST, false).
-record(state_node, {
    procvar_ID = -1,
    var_hasTurn = ((procvar_ID =:= ?const_PID_P)),
    var_msg = "",
    var_peer = (IF =:= ?const_PID_P)
}).
-define(const_NodeSet, sets:from_list([?const_PID_P, ?const_PID_Q])).
-define(const_PID_P, 1).
-define(const_PID_Q, 2).



function_while0(State0) ->
    case
    (true) of
        true ->
            % skip
            case ((State0#state_node.var_hasTurn =:= false)) of
            true ->
                receive
                    Message1 ->
                        State1 = State0#state_node{var_msg = Message1},
                        ?assert((State1#state_node.var_msg =:= "token")),
                        State2 = State1#state_node{var_hasTurn = true}
                end,
                ok;
            false ->
                % skip
                State2 = State0,
                ok
            end,
            % skip
            State3 = State2#state_node{var_hasTurn = false},
            erla_libs_comm:send(State3#state_node.var_peer, "token"),
            function_while0(State3);
        false ->
            State0
    end.
    
process_node(State0) -> 
    % Register process globally
    erla_libs_comm:register_proc(State0#state_node.procvar_ID),
    
    % Body
    State1 = function_while0(State0).
    
start_process_node(Id) ->
    spawn_link(?MODULE, process_node, [#state_node{procvar_ID = Id}]).

