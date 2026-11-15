package SWF7_Requirements {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    // ------------------------------------------------------------------
    // What the stakeholders see: a black-box specification
    // ------------------------------------------------------------------
    package Specification {
        part def LoginService;
    }

    package UserRequirements {
        requirement def <'UR-1'> SecureAccess {
            subject service : Specification::LoginService;
            doc
            /* Users shall be able to log in quickly and securely. */
        }
    }

    // ------------------------------------------------------------------
    // Reusable requirement templates
    // ------------------------------------------------------------------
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

    // ------------------------------------------------------------------
    // The design: a white-box component with measurable properties
    // ------------------------------------------------------------------
    package Design {
        part def LoginService specializes Specification::LoginService {
            attribute responseTime :> ISQ::duration = 0.4 [s];
            attribute maxFailedAttempts : Integer = 5;
            attribute passwordMinLength : Integer = 12;
            attribute usesPasswords : Boolean = true;

            satisfy requirement : SystemRequirements::SecureLogin;
        }
    }

    // ------------------------------------------------------------------
    // System requirements: decomposition of the user requirement
    // ------------------------------------------------------------------
    package SystemRequirements {
        private import Design::*;

        requirement def <'SR-1'> SecureLogin specializes UserRequirements::SecureAccess {
            subject redefines service : LoginService;

            // The subject of each child is bound to the parent's subject by default.
            requirement : ResponseTime;
            requirement : LockOut;
            requirement : PasswordLength;
        }

        requirement def <'SR-1.1'> ResponseTime specializes Templates::UpperLimit {
            subject service : LoginService;
            doc
            /* The login service shall respond within 0.5 s. */
            attribute :>> actual = service.responseTime;
            attribute :>> limit = 0.5 [s];
        }

        requirement def <'SR-1.2'> LockOut {
            subject service : LoginService;
            doc
            /* The login service shall lock an account after at most 5 failed attempts. */
            assume constraint {
                service.usesPasswords
            }
            require constraint {
                service.maxFailedAttempts <= 5
            }
        }

        requirement def <'SR-1.3'> PasswordLength {
            subject service : LoginService;
            doc
            /* The login service shall reject passwords shorter than 12 characters. */
            require constraint {
                service.passwordMinLength >= 12
            }
        }
    }

    // ------------------------------------------------------------------
    // Verification: a test case that checks one requirement
    // ------------------------------------------------------------------
    package Verification {
        private import VerificationCases::*;
        private import Design::*;

        verification def <'VC-1'> ResponseTimeTest {
            subject service : LoginService;
            doc
            /* Send 1000 login requests and measure the 95th percentile response time. */

            objective {
                verify requirement : SystemRequirements::ResponseTime;
            }

            return verdict : VerdictKind = PassIf(service.responseTime <= 0.5 [s]);
        }
    }
}
