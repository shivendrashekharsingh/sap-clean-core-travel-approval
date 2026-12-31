import json

from demo.workflow import Downstream, TravelStore, map_approved


def main():
    store, downstream = TravelStore(), Downstream()
    first = store.create('TRAVELER-001', '2026-02-10', '2026-02-13')
    store.create('TRAVELER-002', '2026-03-01', '2026-03-02')
    store.decide(first.RequestUUID, 'A')
    page = {'value': [request.odata_record() for request in store.approved()]}
    print('Simulated RAP response:')
    print(json.dumps(page, indent=2))
    for record in page['value']:
        outbound = map_approved(record)
        downstream.upsert(outbound)
        print('\nMapped outbound message:')
        print(json.dumps(outbound, indent=2))
    print(f'\nDownstream records: {len(downstream.records)}')


if __name__ == '__main__':
    main()
