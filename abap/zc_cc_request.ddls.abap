@EndUserText.label: 'Travel request service projection'
define root view entity ZC_CC_Request
  provider contract transactional_query
  as projection on ZI_CC_Request
{
  key RequestUUID,
      TravelerRef,
      StartDate,
      EndDate,
      Status
}
