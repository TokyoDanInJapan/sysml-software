package ParcelHubCapstoneSolutionDeployment {
    doc
    /* Reference solution for the capstone, step 6: refrigeration as a variation.
     * The slot has an abstract type, so that a later design can add an option.
     */

    private import ScalarValues::*;
    private import ParcelHubDeployment::*;
    private import ParcelHubDeployment::Platforms::*;
    private import ParcelHubCapstoneSolutionInterfaces::Ports::*;
    private import ParcelHubCapstoneSolutionInterfaces::Interfaces::*;
    private import ParcelHubCapstoneSolutionArchitecture::*;

    part def TemperatureSensor {
        attribute compartmentNumber : Integer;
        port output : TemperatureSensorPort;
    }

    abstract part def Refrigeration {
        doc /* Whether some compartments of a locker unit are chilled. */
        part sensors : TemperatureSensor [0..*];
    }

    part def NoRefrigeration specializes Refrigeration {
        part :>> sensors [0];
    }

    part def CoolingUnit specializes Refrigeration {
        doc /* A cooling unit for four compartments, with a sensor in each. */
        part :>> sensors [4];
    }

    variation part def RefrigerationOption specializes Refrigeration {
        variant part without : NoRefrigeration;
        variant part cooled : CoolingUnit;
    }

    part def ChilledLockerUnit specializes LockerUnit {
        part refrigeration : Refrigeration;
    }

    abstract part chilledFamily :> deploymentFamily {
        doc
        /* One firmware image runs on every locker. Without a cooling unit, the temperature
         * monitor has no sensors and stays idle. The allocation of the firmware image
         * also places the parts of the firmware, such as the temperature monitor.
         */
        part redefines logical : ChilledParcelHubPlatform;
        part redefines lockerUnits : ChilledLockerUnit;

        interface : TemperatureSensorInterface
            connect lockerUnits.refrigeration.sensors.output to logical.locker.sensors;

        allocation coldChainOnHosting : SoftwareDeployment
            allocate logical.cloud.coldChain to hosting;

        // 240 MiB + 12 MiB = 252 MiB
        assert constraint chilledMemoryHeadroom {
            logical.locker.chilledMemoryFootprintMiB <= 256
        }
    }

    part chilledCityNetwork :> chilledFamily {
        doc /* City lockers with chilled compartments, for grocery deliveries. */
        part redefines hosting = hosting::publicCloud;
        part redefines lockerUnits {
            part redefines connectivity : Connectivity = Connectivity::lte;
            part redefines refrigeration : RefrigerationOption = RefrigerationOption::cooled;
        }
    }

    part plainCityNetwork :> chilledFamily {
        doc /* City lockers with the same firmware and no chilled compartments. */
        part redefines hosting = hosting::publicCloud;
        part redefines lockerUnits {
            part redefines connectivity : Connectivity = Connectivity::lte;
            part redefines refrigeration : RefrigerationOption = RefrigerationOption::without;
        }
    }
}
