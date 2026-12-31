managed implementation in class zbp_i_cc_request unique;
strict ( 2 );

define behavior for ZI_CC_Request alias Request
persistent table zcc_request
lock master
{
  create;
  update;
  field ( readonly, numbering : managed ) RequestUUID;
  field ( readonly ) Status;
  determination setInitialStatus on modify { create; }
  validation validateDates on save { create; update; }
  action approve;
  action reject;

  mapping for zcc_request {
    RequestUUID = request_uuid;
    TravelerRef = traveler_ref;
    StartDate   = start_date;
    EndDate     = end_date;
    Status      = status;
  }
}
