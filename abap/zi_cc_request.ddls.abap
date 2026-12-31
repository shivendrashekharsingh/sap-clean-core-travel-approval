@EndUserText.label: 'Travel approval request'
define root view entity ZI_CC_Request
  as select from zcc_request
{
  key request_uuid as RequestUUID,
      traveler_ref as TravelerRef,
      start_date   as StartDate,
      end_date     as EndDate,
      status       as Status
}
