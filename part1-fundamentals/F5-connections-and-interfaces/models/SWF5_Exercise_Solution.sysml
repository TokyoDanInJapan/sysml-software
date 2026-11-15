package SWF5_Exercise_Solution {
    private import ScalarValues::*;

    item def OrderEvent {
        attribute orderId : String;
    }

    item def Ack;

    port def PublishApi {
        in item orderEvent : OrderEvent;
        out item ack : Ack;
    }

    port def SubscribeApi {
        out item orderEvent : OrderEvent;
        in item ack : Ack;
    }

    part def Producer {
        port publisher : ~PublishApi;
    }

    part def MessageBroker {
        port inbound : PublishApi;
        port outbound : SubscribeApi;
    }

    part def Consumer {
        port subscriber : ~SubscribeApi;
    }

    interface def PublishInterface {
        end port client : ~PublishApi;
        end port broker : PublishApi;

        flow of OrderEvent from client.orderEvent to broker.orderEvent;
        flow of Ack from broker.ack to client.ack;
    }

    interface def SubscribeInterface {
        end port broker : SubscribeApi;
        end port client : ~SubscribeApi;

        flow of OrderEvent from broker.orderEvent to client.orderEvent;
        flow of Ack from client.ack to broker.ack;
    }

    part def OrderEventSystem {
        part producer : Producer;
        part broker : MessageBroker;
        part consumer : Consumer;

        interface publishing : PublishInterface connect producer.publisher to broker.inbound;
        interface subscribing : SubscribeInterface connect broker.outbound to consumer.subscriber;
    }
}
