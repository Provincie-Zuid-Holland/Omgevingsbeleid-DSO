from unittest.mock import MagicMock

from dso.act_builder.services.aanlevering_besluit.besluit_versie.besluit_compact.motivering_content import (
    MotiveringContent,
)
from dso.act_builder.state_manager.input_data.besluit import Bijlage, Motivering
from dso.act_builder.state_manager.input_data.resource.besluit_pdf.besluit_pdf import BesluitPdf
from dso.act_builder.state_manager.input_data.resource.besluit_pdf.besluit_pdf_repository import BesluitPdfRepository
from dso.services.ewid.ewid_service import EWIDService
from tests.unit.dso.act_builder.state_manager.input_data.besluit_factories import BesluitFactory
from tests.unit.dso.act_builder.state_manager.input_data.resource.besluit_pdf.besluit_pdf_factory import (
    BesluitPdfFactory,
)
from tests.unit.dso.model_factories import ActFRBRFactory, PubdataFRBRFactory
from tests.unit.xml_compare_test import XMLCompareTest


class TestMotiveringContent(XMLCompareTest):
    def test_create(
        self,
        state_manager_mock,
    ):
        besluit_pdf_repository_mock: BesluitPdfRepository | MagicMock = MagicMock(spec=BesluitPdfRepository)
        frbr_besluit_pdf_1 = PubdataFRBRFactory(expression_version=1).create()
        besluit_pdf_1: BesluitPdf = BesluitPdfFactory(id=1, frbr=frbr_besluit_pdf_1).create()
        besluit_pdf_repository_mock.all.return_value = [besluit_pdf_1]
        besluit_pdf_repository_mock.get.return_value = besluit_pdf_1
        state_manager_mock.input_data.resources.besluit_pdf_repository = besluit_pdf_repository_mock

        state_manager_mock.input_data.publication_settings.provincie_id = "pv28"
        state_manager_mock.input_data.publication_settings.regeling_frbr = ActFRBRFactory(expression_version=1).create()

        act_ewid_service = EWIDService(wid_prefix="pv28")
        state_manager_mock.act_ewid_service = act_ewid_service

        bill_ewid_service = EWIDService(wid_prefix="pv28")
        state_manager_mock.bill_ewid_service = bill_ewid_service

        besluit_factory = BesluitFactory()
        besluit = besluit_factory.create(include_tijd_artikel_inhoud=False)
        besluit.motivering = Motivering(
            nummer="I",
            opschrift="1. Opschrift",
            content="<p>Content 1</p>",
            bijlagen=[
                Bijlage(
                    nummer="I",
                    opschrift="1. Bijlage",
                    content="<p>Content bijlage 1 [REF_BILL_PDF:1]</p>",
                ),
                Bijlage(
                    nummer="II",
                    opschrift="2. Bijlage",
                    content="<p>Content bijlage 2</p>",
                ),
            ],
        )
        state_manager_mock.input_data.besluit = besluit

        motivering_content = MotiveringContent(state_manager_mock)
        actual = motivering_content.create()

        with open(self._get_xml_file_path(__file__), "r") as f:
            expected = f.read()
            assert actual == expected
