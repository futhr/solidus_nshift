# frozen_string_literal: true

require "rails_helper"

RSpec.describe SolidusNshift::ReconcileBooking do
  it "waits through an empty lookup and a late booking before confirming cancellation" do
    operation = double("cancellation", status: "unknown")
    client = double("delivery client")
    fulfillment = double("fulfillment", merchant_reference: "order-1", provider_shipment_id: "shipment-1",
      connection: double("connection", delivery_client: client), clear_error_attributes: {})
    allow(fulfillment).to receive(:latest_operation).with("delivery_cancel").and_return(operation)
    booked = double("shipment", id: "shipment-1", status: "booked")
    canceled = double("shipment", id: "shipment-1", status: "CANCELED")
    expect(client).to receive(:find_shipment).with(reference: "order-1").exactly(3).times
      .and_return(nil, booked, canceled)
    expect(fulfillment).to receive(:update!).with(hash_including(state: "reconciliation_pending")).twice.ordered
    expect(SolidusNshift::Fulfillment).to receive(:transaction).once.ordered.and_yield
    expect(operation).to receive(:mark_succeeded!).with(provider_resource_id: "shipment-1").once.ordered
    expect(fulfillment).to receive(:update!).with(hash_including(state: "canceled")).once.ordered

    3.times { expect(described_class.new(fulfillment:).call).to be(fulfillment) }
  end
end
