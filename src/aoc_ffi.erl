-module(aoc_ffi).
-export([run_part/3, halt/1]).

%% Call Module:Function(Input) if the module and function exist, returning
%% the answer and how long the call took in microseconds (excluding loading).
%% Crashes inside the solution (panic, let assert, ...) are caught and
%% returned as an error so the remaining parts can still run. A Gleam `todo`
%% is reported separately since it means the part isn't written yet.
run_part(Module, Function, Input) ->
    M = binary_to_atom(Module),
    F = binary_to_atom(Function),
    case code:ensure_loaded(M) of
        {module, M} ->
            preload_project_modules(),
            case erlang:function_exported(M, F, 1) of
                true ->
                    Start = erlang:monotonic_time(microsecond),
                    try M:F(Input) of
                        Answer ->
                            Elapsed = erlang:monotonic_time(microsecond) - Start,
                            {ok, {Answer, Elapsed}}
                    catch
                        error:#{gleam_error := todo, message := TodoMessage} ->
                            {error, {todo, TodoMessage}};
                        Class:Reason ->
                            Message = io_lib:format("~p: ~p", [Class, Reason]),
                            {error, {crashed, unicode:characters_to_binary(Message)}}
                    end;
                false ->
                    {error, function_not_found}
            end;
        {error, _} ->
            {error, module_not_found}
    end.

halt(Code) ->
    erlang:halt(Code).

%% The VM loads modules lazily, so without this the first part's timing would
%% include loading gleam_stdlib and friends. Load everything Gleam compiled up
%% front instead.
preload_project_modules() ->
    Dirs = [D || D <- code:get_path(), string:find(D, "/build/") =/= nomatch],
    Modules = [list_to_atom(filename:basename(F, ".beam"))
               || D <- Dirs, F <- filelib:wildcard("*.beam", D)],
    code:ensure_modules_loaded(Modules),
    nil.
