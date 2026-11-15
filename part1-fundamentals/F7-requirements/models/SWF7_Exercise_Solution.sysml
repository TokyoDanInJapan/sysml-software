package SWF7_Exercise_Solution {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    package Specification {
        part def ApiGateway;
    }

    package Templates {
        requirement def UpperLimit {
            doc
            /* The value of {actual} shall not be greater than {limit}. */
            attribute actual;
            attribute limit;
            require constraint {
                actual <= limit
            }
        }
    }

    package Design {
        part def ApiGateway specializes Specification::ApiGateway {
            attribute requestsPerSecondPerClient : Integer = 100;
            attribute upstreamTimeout :> ISQ::duration = 30 [s];

            satisfy requirement : SystemRequirements::OverloadProtection;
        }
    }

    package UserRequirements {
        requirement def <'UR-2'> ProtectBackEnd {
            subject gateway : Specification::ApiGateway;
            doc
            /* The gateway shall protect the back-end services from overload. */
        }
    }

    package SystemRequirements {
        private import Design::*;

        requirement def <'SR-2'> OverloadProtection specializes UserRequirements::ProtectBackEnd {
            subject redefines gateway : ApiGateway;

            requirement : RateLimit;
            requirement : UpstreamTimeout;
        }

        requirement def <'SR-2.1'> RateLimit specializes Templates::UpperLimit {
            subject gateway : ApiGateway;
            doc
            /* The gateway shall accept at most 200 requests per second from each client. */
            attribute :>> actual = gateway.requestsPerSecondPerClient;
            attribute :>> limit = 200;
        }

        requirement def <'SR-2.2'> UpstreamTimeout specializes Templates::UpperLimit {
            subject gateway : ApiGateway;
            doc
            /* The gateway shall stop waiting for an upstream service after at most 60 s. */
            attribute :>> actual = gateway.upstreamTimeout;
            attribute :>> limit = 60 [s];
        }
    }

    package Verification {
        private import VerificationCases::*;
        private import Design::*;

        verification def <'VC-2'> RateLimitTest {
            subject gateway : ApiGateway;
            doc
            /* Send 300 requests per second from one client and count the rejected requests. */

            objective {
                verify requirement : SystemRequirements::RateLimit;
            }

            return verdict : VerdictKind = PassIf(gateway.requestsPerSecondPerClient <= 200);
        }
    }
}
