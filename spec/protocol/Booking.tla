------------------------------ MODULE Booking ------------------------------
EXTENDS Naturals

\* Copy Booking.tla and Booking.cfg into an empty directory and run
\*   java -jar "$TLA2TOOLS_JAR" Booking
\* Change RetryOnEmpty to TRUE in that copy. OneShipment must fail on
\* the second Create. TLC 1.8.0 visits 23 states with automatic retry off.
\* The replay in spec/services/solidus_nshift/reconcile_booking_spec.rb
\* covers the empty lookup, later identification, ambiguous cancellation
\* and stale history. The operation spec checks the PostgreSQL claim.
\* Repeated identical misses and refused claims leave this state unchanged.

\* One merchant reference, two workers. No provider deduplication assumed.
CONSTANT RetryOnEmpty
VARIABLES local, owner, created, remote, missed, stale
vars == <<local, owner, created, remote, missed, stale>>

Init ==
    /\ local = "pending" /\ owner = 0 /\ created = 0 /\ remote = "none"
    /\ missed = FALSE /\ stale = FALSE

Claim(w) ==
    /\ local = "pending" /\ owner = 0
    /\ owner' = w /\ local' = "sending"
    /\ UNCHANGED <<created, remote, missed, stale>>

Create ==
    /\ local = "sending" /\ created < 2
    /\ remote' = "booked" /\ created' = created + 1
    /\ local' = "awaiting" /\ UNCHANGED <<owner, missed, stale>>

\* Lost reply or process failure. Either worker can perform the next lookup.
LoseReply ==
    /\ local = "awaiting" /\ local' = "unknown" /\ owner' = 0
    /\ UNCHANGED <<created, remote, missed, stale>>

EmptyLookup ==
    /\ local = "unknown" /\ ~missed /\ missed' = TRUE
    /\ local' = IF RetryOnEmpty THEN "pending" ELSE "unknown"
    /\ UNCHANGED <<owner, created, remote, stale>>

\* The carrier can cancel before a positive lookup reaches the store.
CarrierCancel ==
    /\ remote = "booked" /\ remote' = "canceled"
    /\ UNCHANGED <<local, owner, created, missed, stale>>

Identify ==
    /\ local \in {"awaiting", "unknown"}
    /\ local' = remote /\ owner' = 0
    /\ UNCHANGED <<created, remote, missed, stale>>

\* Store cancellation needs an identified shipment. Its reply is lost.
Cancel ==
    /\ local = "booked" /\ local' = "canceling" /\ remote' = "canceled"
    /\ UNCHANGED <<owner, created, missed, stale>>

OldHistory ==
    /\ local = "canceling" /\ ~stale /\ stale' = TRUE
    /\ UNCHANGED <<local, owner, created, remote, missed>>

Confirm ==
    /\ local = "canceling" /\ remote = "canceled" /\ local' = "canceled"
    /\ UNCHANGED <<owner, created, remote, missed, stale>>

Next == (\E w \in {1, 2} : Claim(w)) \/ Create \/ LoseReply \/ EmptyLookup
        \/ CarrierCancel \/ Identify \/ Cancel \/ OldHistory \/ Confirm

\* Retrieval may remain unavailable forever. Only safety is unconditional.
Spec == Init /\ [][Next]_vars
OneShipment == created <= 1
NoRebooking == (local = "canceled") => (remote = "canceled" /\ owner = 0)
CancellationSticks == (local = "canceled") ~> [](local = "canceled")
============================================================================
