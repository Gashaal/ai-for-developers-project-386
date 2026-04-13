import "@typespec/http";
import "@typespec/rest";

using Http;
using Rest;

/**
 * Contract-only API for a single-owner booking service.
 * Guests can browse event types and create bookings without accounts.
 */
@service(#{ title: "Booking Service" })
namespace BookingService;

/**
 * A bookable event template configured by the calendar owner.
 */
model EventType {
  /** Stable identifier for the event type. */
  id: string;

  /** Public display name shown to guests. */
  name: string;

  /** Public description explaining the event type. */
  description: string;

  /** Duration of the booking in minutes. */
  durationMinutes: int32;
}

/**
 * A confirmed guest booking for a specific event type.
 */
model Booking {
  /** Stable identifier for the booking. */
  id: string;

  /** Identifier of the selected event type. */
  eventTypeId: string;

  /** Snapshot of the event type name at booking time. */
  eventTypeName: string;

  /** Booking start timestamp in ISO 8601 UTC format. */
  startAt: utcDateTime;

  /** Booking end timestamp in ISO 8601 UTC format. */
  endAt: utcDateTime;

  /** Guest full name. */
  guestName: string;

  /** Guest email address. */
  guestEmail: string;

  /** Optional guest notes for the owner. */
  notes?: string;

  /** Timestamp when the booking was created in ISO 8601 UTC format. */
  createdAt: utcDateTime;
}

/**
 * A free time range that can be booked for a given event type.
 */
model AvailableSlot {
  /** Slot start timestamp in ISO 8601 UTC format. */
  startAt: utcDateTime;

  /** Slot end timestamp in ISO 8601 UTC format. */
  endAt: utcDateTime;
}

/**
 * Request payload for creating a guest booking.
 */
model CreateBookingRequest {
  /** Existing event type identifier. */
  eventTypeId: string;

  /** Requested booking start timestamp in ISO 8601 UTC format. */
  startAt: utcDateTime;

  /** Guest full name. */
  guestName: string;

  /** Guest email address. */
  guestEmail: string;

  /** Optional guest notes for the owner. */
  notes?: string;
}

/**
 * Request payload for creating an event type.
 */
model CreateEventTypeRequest {
  /** Public display name shown to guests. */
  name: string;

  /** Public description explaining the event type. */
  description: string;

  /** Duration of the booking in minutes. */
  durationMinutes: int32;
}

/**
 * Optional range used when querying available slots.
 * The server must reject ranges outside the next 14 days window.
 */
model AvailableSlotsQuery {
  /** Optional lower bound for slot search in ISO 8601 UTC format. */
  @query from?: utcDateTime;

  /** Optional upper bound for slot search in ISO 8601 UTC format. */
  @query to?: utcDateTime;
}

/**
 * Wrapper for event type collection responses.
 */
model EventTypeList {
  /** Event types visible to the caller. */
  items: EventType[];
}

/**
 * Wrapper for available slot collection responses.
 */
model AvailableSlotList {
  /** Free slots matching the query window. */
  items: AvailableSlot[];
}

/**
 * Wrapper for booking collection responses.
 */
model BookingList {
  /** Upcoming bookings for the single calendar owner. */
  items: Booking[];
}

/**
 * Shared shape for API errors.
 */
@error
model ErrorResponse {
  /** Machine-readable application error code. */
  code: string;

  /** Human-readable explanation of the failure. */
  message: string;
}

/**
 * 400 error response.
 */
model BadRequestError extends ErrorResponse {
  @statusCode statusCode: 400;
}

/**
 * 404 error response.
 */
model NotFoundError extends ErrorResponse {
  @statusCode statusCode: 404;
}

/**
 * 409 error response.
 */
model ConflictError extends ErrorResponse {
  @statusCode statusCode: 409;
}

/**
 * 422 error response.
 */
model ValidationError extends ErrorResponse {
  @statusCode statusCode: 422;
}

/**
 * Public guest-facing endpoints.
 */
@tag("Public")
namespace Public {
  /**
   * Event types that can be booked by guests.
   */
  @route("/event-types")
  interface EventTypes {
    /**
     * List all public event types.
     */
    @get list(): EventTypeList;

    /**
     * Read a single event type by id.
     */
    @get read(@path id: string): EventType | NotFoundError;

    /**
     * List free slots for an event type within the next 14 days.
     * The server must validate the optional range and reject invalid or out-of-window queries.
     */
    @route("/{id}/available-slots")
    @get
    listAvailableSlots(
      @path id: string,
      ...AvailableSlotsQuery,
    ): AvailableSlotList | BadRequestError | NotFoundError | ValidationError;
  }

  /**
   * Guest booking creation endpoint.
   */
  @route("/bookings")
  interface Bookings {
    /**
     * Create a booking for an existing event type.
     * The server derives the booking end time from the event type duration.
     */
    @post
    create(
      @body body: CreateBookingRequest,
    ): {
      @statusCode statusCode: 201;
      ...Booking;
    } | BadRequestError | NotFoundError | ConflictError | ValidationError;
  }
}

/**
 * Admin endpoints for the single predefined calendar owner.
 */
@tag("Admin")
namespace Admin {
  /**
   * Admin event type management endpoints.
   */
  @route("/admin/event-types")
  interface EventTypes {
    /**
     * Create a new event type.
     */
    @post
    create(
      @body body: CreateEventTypeRequest,
    ): {
      @statusCode statusCode: 201;
      ...EventType;
    } | BadRequestError | ValidationError;

    /**
     * List all event types visible to the owner.
     */
    @get
    list(): EventTypeList;

    /**
     * Read a single event type by id.
     */
    @get
    @route("/{id}")
    read(@path id: string): EventType | NotFoundError;
  }

  /**
   * Admin booking read endpoints.
   */
  @route("/admin/bookings")
  interface Bookings {
    /**
     * List upcoming confirmed bookings.
     */
    @get
    @route("/upcoming")
    listUpcoming(): BookingList;
  }
}
