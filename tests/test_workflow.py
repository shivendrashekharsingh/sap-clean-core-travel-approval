import unittest

from demo.workflow import Downstream, TravelStore, map_approved


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        self.store = TravelStore()

    def test_create_and_approve(self):
        request = self.store.create('TRAVELER-001', '2026-02-10', '2026-02-13')
        self.assertEqual(request.Status, 'N')
        approved = self.store.decide(request.RequestUUID, 'A')
        self.assertEqual(approved.Status, 'A')
        self.assertEqual(self.store.approved(), [approved])

    def test_reject_excludes_request_from_integration(self):
        request = self.store.create('TRAVELER-001', '2026-02-10', '2026-02-10')
        self.store.decide(request.RequestUUID, 'R')
        self.assertEqual(self.store.approved(), [])
        with self.assertRaises(ValueError):
            self.store.decide(request.RequestUUID, 'A')

    def test_invalid_dates_and_reference(self):
        for traveler, start, end in [('', '2026-01-01', '2026-01-02'),
                                     ('T', '2026-02-02', '2026-01-01'),
                                     ('T', 'bad-date', '2026-01-01')]:
            with self.subTest(traveler=traveler, start=start):
                with self.assertRaises(ValueError):
                    self.store.create(traveler, start, end)

    def test_mapping_and_repeat_upsert(self):
        request = self.store.create('TRAVELER-001', '2026-02-10', '2026-02-13')
        record = self.store.decide(request.RequestUUID, 'A').odata_record()
        message = map_approved(record)
        self.assertEqual(message['status'], 'APPROVED')
        self.assertEqual(message['requestId'], request.RequestUUID)
        target = Downstream()
        target.upsert(message)
        target.upsert(message)
        self.assertEqual(len(target.records), 1)

    def test_mapping_rejects_incomplete_or_unapproved_records(self):
        for record in [{}, {'Status': 'A'}, {'Status': 'N'}]:
            with self.subTest(record=record):
                with self.assertRaises(ValueError):
                    map_approved(record)


if __name__ == '__main__':
    unittest.main()
