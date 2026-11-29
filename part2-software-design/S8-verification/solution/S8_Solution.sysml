package ParcelHubS8_Solution {
    doc /* Solution for the module S8 exercise. */

    private import ScalarValues::*;
    private import VerificationCases::*;
    private import ParcelHubRequirements::Templates::*;
    private import ParcelHubRequirements::SystemRequirements::*;
    private import ParcelHubLogicalArchitecture::CloudServices::*;

    requirement def <'SWR-04'> NotificationPathBudget specializes MaximumDuration {
        doc /* The cloud back end shall deliver a notification within 45 seconds of a deposit event. */
        subject backend : CloudBackend;
        attribute :>> measured = backend.notificationDelay;
        attribute :>> limit = 45 [SI::s];
    }

    dependency swr04FromSr03 from NotificationPathBudget to NotificationDelay;

    part cloudBackendDesign : CloudBackend {
        satisfy requirement : NotificationPathBudget;
    }

    verification def <'TC-03'> NotificationDelayTest {
        doc
        /* Staging test. Publish 50 deposit events and measure the time until
         * the SMS gateway stub receives each notification.
         */
        subject backend : CloudBackend;
        objective delayObjective {
            verify requirement budget : NotificationPathBudget;
        }

        attribute worstMeasuredDelay :> ISQ::duration;

        first start;
        then action publishDepositEvents;
        then action recordGatewayArrivals;
        then done;

        return verdict : VerdictKind =
            if worstMeasuredDelay <= delayObjective.budget.limit ? VerdictKind::pass else VerdictKind::fail;
    }
}
