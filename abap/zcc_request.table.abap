@EndUserText.label : 'Travel approval requests'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zcc_request {
  key client       : abap.clnt not null;
  key request_uuid : abap.raw(16) not null;
  traveler_ref     : abap.char(20);
  start_date       : abap.dats;
  end_date         : abap.dats;
  status           : abap.char(1);
}
