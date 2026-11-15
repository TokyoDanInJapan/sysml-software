package ParcelHubInterfaces {
    doc
    /* Interface view of ParcelHub (module S5).
     * Messages: the data contracts that cross component boundaries.
     * Ports: the API contracts that components offer or use.
     * Interfaces: the connections between ports, with their message flows.
     */

    private import ParcelHubFoundation::*;

    // ==================================================================
    // Messages (data contracts)
    // ==================================================================
    package Messages {
        private import ScalarValues::*;

        enum def CompartmentSize {
            enum small;
            enum medium;
            enum large;
        }

        enum def DoorState {
            enum locked;
            enum unlocked;
            enum open;
            enum jammed;
        }

        // --- Carrier API (synchronous, HTTPS and JSON) ---
        item def BookingRequest {
            doc /* A courier company asks for a compartment for one parcel. */
            attribute parcelId : String;
            attribute size : CompartmentSize;
            attribute recipientPhone : String;
            attribute preferredLockerId : String;
        }

        item def BookingResponse {
            attribute bookingId : String;
            attribute accepted : Boolean;
            attribute lockerId : String;
            attribute compartmentNumber : Integer;
        }

        // --- Locker to cloud link (asynchronous, MQTT) ---
        item def DepositEvent {
            attribute bookingId : String;
            attribute compartmentNumber : Integer;
        }

        item def CollectionEvent {
            attribute bookingId : String;
            attribute collectedOffline : Boolean;
        }

        item def Heartbeat {
            attribute lockerId : String;
            attribute firmwareVersion : String;
        }

        item def CodeIssued {
            doc
            /* The cloud sends the hash of a new pickup code to the locker.
             * The locker never receives the code in clear text.
             */
            attribute bookingId : String;
            attribute codeHash : String;
            attribute compartmentNumber : Integer;
        }

        item def UnlockCommand {
            attribute compartmentNumber : Integer;
        }

        // --- Inside the locker ---
        item def CodeEntered {
            attribute code : String;
        }

        item def CodeCheckResult {
            attribute isValid : Boolean;
            attribute compartmentNumber : Integer;
        }

        item def ScreenMessage {
            attribute text : String;
        }

        item def DoorStatus {
            attribute compartmentNumber : Integer;
            attribute doorState : DoorState;
        }

        // --- Cloud internals and external messaging ---
        item def DomainEvent {
            doc /* An event that one cloud service publishes for others. */
            attribute eventType : String;
            attribute bookingId : String;
        }

        item def Notification {
            attribute recipientPhone : String;
            attribute text : String;
        }

        item def ParcelQuery {
            attribute recipientPhone : String;
        }

        item def ParcelInfo {
            attribute bookingId : String;
            attribute lockerId : String;
            attribute pickupCode : String;
        }
    }

    // ==================================================================
    // Ports (API contracts)
    // ==================================================================
    package Ports {
        private import Messages::*;

        port def CarrierApi {
            doc
            /* Booking API for courier companies, seen from the provider side.
             * A client uses the conjugated port ~CarrierApi.
             */
            in item bookingRequest : BookingRequest;
            out item bookingResponse : BookingResponse;
        }

        port def RecipientApi {
            doc /* API for the recipient mobile app, seen from the provider side. */
            in item parcelQuery : ParcelQuery;
            out item parcelInfo : ParcelInfo;
        }

        port def LockerCloudPort {
            doc
            /* Asynchronous link between a locker and the cloud, seen from the locker.
             * The cloud side uses the conjugated port ~LockerCloudPort.
             */
            out item depositEvent : DepositEvent;
            out item collectionEvent : CollectionEvent;
            out item heartbeat : Heartbeat;
            in item codeIssued : CodeIssued;
            in item remoteUnlock : UnlockCommand;
        }

        port def TouchPanelPort {
            doc /* The touchscreen, seen from the locker software. */
            in item codeEntered : CodeEntered;
            out item screenMessage : ScreenMessage;
        }

        port def CodeCheckPort {
            doc /* Request side of the in-process code check. */
            out item codeEntered : CodeEntered;
            in item result : CodeCheckResult;
        }

        port def DoorControlPort {
            doc /* Command side of door control. The door driver uses ~DoorControlPort. */
            out item unlock : UnlockCommand;
            in item status : DoorStatus;
        }

        port def EventPublisher {
            doc /* Publish side of the cloud event bus. Subscribers use ~EventPublisher. */
            out item domainEvent : DomainEvent;
        }

        port def NotificationPort {
            doc /* Send side of the SMS and push-notification gateway. */
            out item notification : Notification;
        }
    }

    // ==================================================================
    // Interfaces (port-to-port connections with flows)
    // ==================================================================
    package Interfaces {
        private import Messages::*;
        private import Ports::*;

        interface def CarrierApiInterface {
            @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
            end port client : ~CarrierApi;
            end port provider : CarrierApi;

            flow of BookingRequest from client.bookingRequest to provider.bookingRequest;
            flow of BookingResponse from provider.bookingResponse to client.bookingResponse;
        }

        interface def RecipientApiInterface {
            @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
            end port client : ~RecipientApi;
            end port provider : RecipientApi;

            flow of ParcelQuery from client.parcelQuery to provider.parcelQuery;
            flow of ParcelInfo from provider.parcelInfo to client.parcelInfo;
        }

        interface def LockerCloudInterface {
            @Protocol { kind = ProtocolKind::mqtt; version = "5.0"; }
            end port locker : LockerCloudPort;
            end port cloud : ~LockerCloudPort;

            flow of DepositEvent from locker.depositEvent to cloud.depositEvent;
            flow of CollectionEvent from locker.collectionEvent to cloud.collectionEvent;
            flow of Heartbeat from locker.heartbeat to cloud.heartbeat;
            flow of CodeIssued from cloud.codeIssued to locker.codeIssued;
            flow of UnlockCommand from cloud.remoteUnlock to locker.remoteUnlock;
        }

        interface def CodeCheckInterface {
            @Protocol { kind = ProtocolKind::inProcess; version = "1"; }
            end port requester : CodeCheckPort;
            end port checker : ~CodeCheckPort;

            flow of CodeEntered from requester.codeEntered to checker.codeEntered;
            flow of CodeCheckResult from checker.result to requester.result;
        }

        interface def DoorControlInterface {
            @Protocol { kind = ProtocolKind::gpio; version = "1"; }
            end port controller : DoorControlPort;
            end port driver : ~DoorControlPort;

            flow of UnlockCommand from controller.unlock to driver.unlock;
            flow of DoorStatus from driver.status to controller.status;
        }

        interface def EventChannel {
            @Protocol { kind = ProtocolKind::inProcess; version = "event bus"; }
            end port publisher : EventPublisher;
            end port subscriber : ~EventPublisher;

            flow of DomainEvent from publisher.domainEvent to subscriber.domainEvent;
        }
    }
}
