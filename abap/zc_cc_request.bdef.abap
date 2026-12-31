projection;
strict ( 2 );

define behavior for ZC_CC_Request alias Request
{
  use create;
  use update;
  use action approve;
  use action reject;
}
