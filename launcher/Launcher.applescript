-- Local launcher for the user's already installed independent community copy.
on run
    try
        set launchScript to POSIX path of (path to resource "launch.sh")
        with timeout of 300 seconds
            do shell script "/bin/bash " & quoted form of launchScript
        end timeout
    on error errorMessage number errorNumber
        if errorNumber is not -128 then
            display dialog errorMessage with title "Defilade Trainer" buttons {"OK"} default button "OK" with icon caution
        end if
    end try
end run
