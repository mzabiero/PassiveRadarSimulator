function clearTimers()
    tim = timerfind;
    if ~isempty(tim)
        stop(timerfindall);
        delete(timerfindall);
    end
end