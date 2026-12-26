import json, pathlib, unittest, unicodedata
rows=json.loads((pathlib.Path(__file__).resolve().parents[1]/'data/emoji.json').read_text())
def normalize(s): return ''.join(c for c in unicodedata.normalize('NFD',s.casefold()) if not unicodedata.category(c).startswith('M'))
class CatalogTest(unittest.TestCase):
 def test_unique(self): self.assertEqual(len(rows),len({r['emoji'] for r in rows}))
 def test_fields(self):
  for r in rows: self.assertTrue(all(r[k] for k in ('emoji','pt','en','category')))
 def test_categories(self): self.assertEqual(len({r['category'] for r in rows}),9)
 def test_search(self):
  for q,e in [('coracao','❤️'),('heart','❤️'),('cafe','☕'),('brasil','🇧🇷'),('programador','👨‍💻')]:
   self.assertTrue(any(r['emoji']==e and q in normalize(r['pt']+' '+r['en']) for r in rows))
 def test_sequences(self):
  for e in ['👨‍💻','❤️‍🔥','👍🏽','🇧🇷']: self.assertIn(e,{r['emoji'] for r in rows})
if __name__=='__main__': unittest.main()
