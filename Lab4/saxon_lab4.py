import sys
from pathlib import Path
import saxonche

queries = {
    1: '''
for $p in /goods/entry
where $p/quantity > 5 and $p/discount > 10
order by xs:integer($p/discount) descending
return <product>{$p/name, $p/quantity, $p/discount}</product>
''',
    2: '''
for $tablet at $rank in (
    for $p in /goods/entry[category = "Tablet"]
    order by xs:integer($p/price) ascending
    return $p
)
return <tablet rank="{$rank}">{$tablet/name, $tablet/price}</tablet>
''',
    3: '''
let $maxDiscount := max(/goods/entry/discount)
for $p in /goods/entry[discount = $maxDiscount]
return <product>{$p/name, $p/discount}</product>
''',
    4: '''/goods/entry[name = "Winovo Thinkpod P16"]/price''',
    5: '''
for $cat in ("Desktop", "Laptop", "Tablet")
let $minPrice := min(/goods/entry[category = $cat]/price)
for $p in /goods/entry[category = $cat and price = $minPrice]
return <product>{$p/category, $p/name, $p/price}</product>
''',
}

if len(sys.argv) > 2 or (len(sys.argv) == 2 and sys.argv[1] not in ('1', '2', '3', '4', '5')):
    raise SystemExit('Usage: python saxon_lab4.py [1|2|3|4|5]')

selected = [int(sys.argv[1])] if len(sys.argv) == 2 else list(queries)
xml_path = Path(__file__).parent / 'ProductsBySupplier.xml'

with saxonche.PySaxonProcessor(license=False) as proc:
    file = proc.parse_xml(xml_file_name=str(xml_path))
    for number in selected:
        print(f'\nQuestion {number}')
        print('-' * 40)
        if number == 4:
            xpath_processor = proc.new_xpath_processor()
            xpath_processor.set_context(xdm_item=file)
            result = xpath_processor.evaluate(queries[number])
            print(result if result is not None else 'Product not found')
        else:
            xquery_processor = proc.new_xquery_processor()
            xquery_processor.set_context(xdm_item=file)
            xquery_processor.set_property('!indent', 'yes')
            xquery_processor.set_property('!omit-xml-declaration', 'yes')
            xquery_processor.set_query_content(queries[number])
            print(xquery_processor.run_query_to_string())
            xquery_processor.clear_properties()
