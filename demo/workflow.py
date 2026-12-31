"""In-memory business rules and an equivalent of the CPI mapping."""
from dataclasses import asdict, dataclass, replace
from datetime import date
from uuid import UUID, uuid4


@dataclass(frozen=True)
class Request:
    RequestUUID: str
    TravelerRef: str
    StartDate: str
    EndDate: str
    Status: str = 'N'

    def odata_record(self) -> dict:
        return asdict(self)


class TravelStore:
    def __init__(self):
        self._requests: dict[str, Request] = {}

    def create(self, traveler: str, start: str, end: str) -> Request:
        if not traveler.strip() or len(traveler) > 20:
            raise ValueError('Traveler reference must contain 1 to 20 characters')
        start_date, end_date = date.fromisoformat(start), date.fromisoformat(end)
        if end_date < start_date:
            raise ValueError('End date must be on or after start date')
        request = Request(str(uuid4()), traveler, start_date.isoformat(), end_date.isoformat())
        self._requests[request.RequestUUID] = request
        return request

    def decide(self, request_id: str, decision: str) -> Request:
        if decision not in ('A', 'R'):
            raise ValueError('Decision must be A or R')
        request = self._requests[request_id]
        if request.Status != 'N':
            raise ValueError('Only new requests can be decided')
        updated = replace(request, Status=decision)
        self._requests[request_id] = updated
        return updated

    def approved(self) -> list[Request]:
        return [request for request in self._requests.values() if request.Status == 'A']


def map_approved(record: dict) -> dict:
    if not isinstance(record, dict) or record.get('Status') != 'A':
        raise ValueError('Expected one approved request')
    if any(not record.get(field) for field in ('RequestUUID', 'TravelerRef', 'StartDate', 'EndDate')):
        raise ValueError('Missing required request fields')
    return {
        'requestId': str(UUID(record['RequestUUID'])),
        'travelerRef': record['TravelerRef'],
        'startDate': record['StartDate'],
        'endDate': record['EndDate'],
        'status': 'APPROVED',
    }


class Downstream:
    def __init__(self):
        self.records: dict[str, dict] = {}

    def upsert(self, message: dict) -> None:
        self.records[message['requestId']] = dict(message)
