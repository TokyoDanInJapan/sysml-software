package SWF6_States {
    private import ScalarValues::*;
    private import SI::*;

    // Events that trigger transitions
    item def StartCommand;
    item def StopCommand;
    item def LoginRequest;
    item def Logout;
    item def SessionStatus {
        attribute status : String;
    }

    // ------------------------------------------------------------------
    // The lifecycle of a service instance, with a parallel state
    // ------------------------------------------------------------------
    state def ServiceInstance {
        attribute errorRate : Real default 0.0;
        attribute cpuLoad : Real default 0.0;

        first start
            then stopped;

        state stopped;
            accept StartCommand then starting;

        state starting;
            accept after 30 [SI::s] then running;

        state running parallel {
            state health {
                first start
                    then healthy;

                state healthy;
                    accept when errorRate > 0.05 then degraded;
                state degraded;
                    accept when errorRate <= 0.05 then healthy;
            }

            state scaling {
                first start
                    then normal;

                state normal;
                    accept when cpuLoad > 0.8 then scaledOut;
                state scaledOut;
                    accept when cpuLoad < 0.3 then normal;
            }
        }
            accept StopCommand then stopped;
    }

    // ------------------------------------------------------------------
    // A login session with guards, effects, timeouts and entry/exit
    // ------------------------------------------------------------------
    state def LoginSession {
        attribute failedAttempts : Integer default 0;
        attribute maxAttempts : Integer default 5;
        ref port client;

        first start
            then loggedOut;

        state loggedOut;
            accept LoginRequest via client
            if failedAttempts < maxAttempts
            then active;
            accept when failedAttempts >= maxAttempts
            then locked;

        state active {
            entry send new SessionStatus("active") via client;
            do action refreshToken;
            exit send new SessionStatus("closed") via client;
        }
            accept Logout via client then loggedOut;
            accept after 15 [SI::minute] then loggedOut;

        state locked;
            accept after 30 [SI::minute] then loggedOut;
    }

    // ------------------------------------------------------------------
    // Components that perform actions and exhibit states
    // ------------------------------------------------------------------
    part def OrderService {
        perform action handleOrder : SWF6_Actions::ProcessOrder;
        exhibit state lifecycle : ServiceInstance;
    }

    part def LoginService {
        exhibit state session : LoginSession;
    }
}
