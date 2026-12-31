CLASS lhc_Request DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS setInitialStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Request~setInitialStatus.
    METHODS validateDates FOR VALIDATE ON SAVE
      IMPORTING keys FOR Request~validateDates.
    METHODS approve FOR MODIFY IMPORTING keys FOR ACTION Request~approve.
    METHODS reject FOR MODIFY IMPORTING keys FOR ACTION Request~reject.
ENDCLASS.

CLASS lhc_Request IMPLEMENTATION.
  METHOD setInitialStatus.
    MODIFY ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request UPDATE FIELDS ( Status )
      WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = 'N' ) ).
  ENDMETHOD.

  METHOD validateDates.
    READ ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request FIELDS ( StartDate EndDate TravelerRef )
      WITH CORRESPONDING #( keys ) RESULT DATA(requests).
    LOOP AT requests INTO DATA(request).
      IF request-StartDate IS INITIAL OR request-EndDate IS INITIAL
         OR request-EndDate < request-StartDate OR request-TravelerRef IS INITIAL.
        APPEND VALUE #( %tky = request-%tky ) TO failed-request.
        APPEND VALUE #( %tky = request-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = 'Traveler reference and a valid date range are required.' ) ) TO reported-request.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD approve.
    READ ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request FIELDS ( Status ) WITH CORRESPONDING #( keys ) RESULT DATA(requests).
    LOOP AT requests INTO DATA(request) WHERE Status <> 'N'.
      APPEND VALUE #( %tky = request-%tky ) TO failed-request.
      APPEND VALUE #( %tky = request-%tky
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
          text = 'Only new requests can be approved.' ) ) TO reported-request.
    ENDLOOP.
    MODIFY ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request UPDATE FIELDS ( Status )
      WITH VALUE #( FOR row IN requests WHERE ( Status = 'N' )
        ( %tky = row-%tky Status = 'A' ) ).
  ENDMETHOD.

  METHOD reject.
    READ ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request FIELDS ( Status ) WITH CORRESPONDING #( keys ) RESULT DATA(requests).
    LOOP AT requests INTO DATA(request) WHERE Status <> 'N'.
      APPEND VALUE #( %tky = request-%tky ) TO failed-request.
      APPEND VALUE #( %tky = request-%tky
        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
          text = 'Only new requests can be rejected.' ) ) TO reported-request.
    ENDLOOP.
    MODIFY ENTITIES OF zi_cc_request IN LOCAL MODE
      ENTITY Request UPDATE FIELDS ( Status )
      WITH VALUE #( FOR row IN requests WHERE ( Status = 'N' )
        ( %tky = row-%tky Status = 'R' ) ).
  ENDMETHOD.
ENDCLASS.
