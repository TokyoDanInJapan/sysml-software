package SWF5_Exercise_Challenge {
    private import ScalarValues::*;

    // A publish-subscribe system: a producer publishes order events to a
    // message broker, and a consumer receives them from the broker.

    item def OrderEvent {
        attribute orderId : String;
    }

    item def Ack;

    // TODO 1: Define a port def "PublishApi" from the broker's side.
    //         The broker receives an OrderEvent and returns an Ack.

    // TODO 2: Define a port def "SubscribeApi" from the broker's side.
    //         The broker sends an OrderEvent and receives an Ack.

    part def Producer {
        // TODO 3: Add a port "publisher" (the client side of PublishApi).
    }

    part def MessageBroker {
        // TODO 4: Add the ports "inbound" (PublishApi) and "outbound" (SubscribeApi).
    }

    part def Consumer {
        // TODO 5: Add a port "subscriber" (the client side of SubscribeApi).
    }

    // TODO 6: Define the interface defs "PublishInterface" and
    //         "SubscribeInterface", each with two ends and two flows.

    part def OrderEventSystem {
        part producer : Producer;
        part broker : MessageBroker;
        part consumer : Consumer;

        // TODO 7: Connect the producer to the broker and the broker to
        //         the consumer with the two interfaces.
    }
}
