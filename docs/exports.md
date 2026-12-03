# Exporting to collection sites

None of these sites offers a public API for an app to add cards (Moxfield has none; EchoMTG's needs its own
internal card IDs), so the Export tab writes each site's own import file. Use **Share**, **Save file** or
**Open site**.

| Destination | File | Matches printings by | Where to import |
| --- | --- | --- | --- |
| Moxfield | Moxfield CSV: Count, Tradelist Count, Name, Edition, Condition, Language, Foil, Tags, Last Modified, Collector Number, Alter, Proxy, Purchase Price | Set code + collector number | Collection, Import |
| ManaBox | ManaBox CSV with Scryfall ID | Scryfall ID | Collection tab menu, Import, CSV |
| MythicHub / Mythic Tools | Same ManaBox CSV | Scryfall ID | Import Collection, ManaBox format |
| Archidekt | CSV with Scryfall ID | Scryfall ID | Collection, Import |
| Deckbox | Deckbox CSV | Set name + card number | Inventory, Import |
| EchoMTG, Cardsphere, CardNexus, others | Generic CSV with Scryfall ID and TCGplayer ID | Scryfall ID | Each site's CSV import |
| Paste boxes | Text: `1 Lightning Bolt (2X2) 117 *F*` | Set code + number | Moxfield or Archidekt add-cards, MythicHub text import |

Test with a few cards first: Moxfield and Deckbox match by set and number; ManaBox and Archidekt
condition labels were built from their docs and haven't been tested yet.

Set names, collector numbers, prices and TCGplayer IDs are filled from Scryfall when online. **Update details**
on the Cards tab refreshes them for the whole list.
