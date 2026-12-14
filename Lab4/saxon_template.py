import saxonche
from pathlib import Path

proc = saxonche.PySaxonProcessor(license=False)
xquery_processor = proc.new_xquery_processor()

xml_path = Path(__file__).parent / "ProductsBySupplier.xml"

file = proc.parse_xml(xml_file_name=str(xml_path))
xquery_processor.set_context(xdm_item=file)

xquery_processor.set_query_content("""
    count(/goods/entry)
""")

result = xquery_processor.run_query_to_string()

print(result)

xquery_processor.clear_properties()