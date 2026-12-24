import sys
sys.path.insert(0, 'tool')
import answer_key as K
xml = open('/tmp/asv4/store-shots-phone/en_1290x2796_20_question.xml', encoding='utf-8', errors='replace').read()
ns = K.nodes(xml)
print("nodes:", len(ns))
for n in ns[14:]:
    print(repr(n[0][:60]), n[1:])
