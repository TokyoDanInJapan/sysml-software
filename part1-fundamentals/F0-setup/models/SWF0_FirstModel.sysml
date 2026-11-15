package SWF0_FirstModel {
    doc /* A first model to check that the tools work. */

    private import ScalarValues::*;

    part def Greeter {
        doc /* A service that returns a greeting. */
        attribute greeting : String default "Hello, SysML v2";
        attribute replicas : Integer default 1;
    }

    part greeter : Greeter;
}
