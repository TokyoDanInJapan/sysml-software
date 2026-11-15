package ParcelHubS5_Solution {
    doc /* Solution for the module S5 exercise. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Messages::*;
    private import ParcelHubInterfaces::Ports::*;

    item def CancellationRequest {
        attribute bookingId : String;
    }

    item def CancellationResponse {
        attribute bookingId : String;
        attribute cancelled : Boolean;
    }

    port def CarrierApiV2 specializes CarrierApi {
        doc /* Version 2 of the Carrier API. It adds cancellation and keeps every version 1 feature. */
        in item cancellationRequest : CancellationRequest;
        out item cancellationResponse : CancellationResponse;
    }

    interface def CarrierApiV2Interface {
        @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
        end port client : ~CarrierApiV2;
        end port provider : CarrierApiV2;

        flow of BookingRequest from client.bookingRequest to provider.bookingRequest;
        flow of BookingResponse from provider.bookingResponse to client.bookingResponse;
        flow of CancellationRequest from client.cancellationRequest to provider.cancellationRequest;
        flow of CancellationResponse from provider.cancellationResponse to client.cancellationResponse;
    }
}
