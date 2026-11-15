package ParcelHubS8_Exercise {
    doc /* Exercise for module S8. Derive, claim and verify a notification budget. */

    private import ScalarValues::*;
    private import VerificationCases::*;
    private import ParcelHubRequirements::Templates::*;
    private import ParcelHubRequirements::SystemRequirements::*;
    private import ParcelHubLogicalArchitecture::CloudServices::*;

    // TODO 1: Add <'SWR-04'> NotificationPathBudget. Specialise MaximumDuration,
    //         use a CloudBackend as the subject and set the limit to 45 seconds.
    //         Add a dependency from SWR-04 to NotificationDelay (SR-03).

    // TODO 2: Add a part cloudBackendDesign : CloudBackend that satisfies SWR-04.

    // TODO 3: Add verification def <'TC-03'> NotificationDelayTest that verifies SWR-04.
}
