# Krvavá krypta

Otevři `project.godot` v Godotu 4.8 a stiskni **F5**. Výchozí FPS scéna `fps.tscn` startuje do české nabídky.

![Výběr běhu](title.png)

## FPS pod katedrálou

Vyber si postavu a projdi šest síní v pevném pořadí. Ve třetí síni čeká Řezník, v šesté Železný kat. WASD ovládá pohyb, myš míření, levé tlačítko palbu a mezerník úskok. Esc otevře pauzu. Po konci běhu můžeš začít znovu klávesou R.

| Postava | Srdce | Vlastnost | První relikvie |
|---|---|---|---|
| Kajícník | 12 | Vyrovnaná palba | Trn |
| Šelma | 8 | Rychlejší palba a běh | Upír |
| Strážkyně | 10 | Silnější střely | Mráz |

![Boj](fps.png)

Po boji přistup k oltáři a pak projdi zelenou bránou. Každý běh nabídne pět náhodně seřazených relikvií navíc. Z osmi možných efektů tak můžeš zkombinovat šest. Rozštěp zdvojí střelu, Trn ji nechá proletět více cíli a Pekelná síra při každém zásahu popálí okolí.

![Relikvie na oltáři](altar.png)

**Ukládání** probíhá automaticky při vstupu do síně. Volba v pauze uloží stejný kontrolní bod. Pokračování zachová postavu, životy, pořadí odměn a vybavení ze začátku dané síně. Je k dispozici jedna místní pozice. Nový běh ji přepíše, smrt nebo výhra běh ukončí.

- `godot --headless --script test_menu.gd` prověří postavy a nabídku.
- `godot --headless --fixed-fps 60 fps.tscn -- --verify-save` projde hru a načte testovací pozici ve třetí síni.
- `godot fps.tscn -- --demo` předvede automatický průchod bez přepsání hráčovy pozice.

## Samostatná verze shora

Otevři `forest.tscn` a stiskni **F6**. Další popis se týká této alternativní verze. Původní cvičná scéna `main.tscn` je zachovaná.

![Souboj v kryptě](preview.png)

## Cíl

Najdi v 19 propojených místnostech Řezníka z hlubin a Matku moru. Poraz oba v libovolném pořadí. Červená X na mapě označují bossy, bílá tečka tebe a zlaté místnosti nesebranou kořist. Dveře se otevřou po vyčištění místnosti. Projdi přes zelenou šipku. Můžeš se vrátit pro předmět nebo krev.

| Klávesa | Akce |
| --- | --- |
| WASD | Pohyb |
| Levé tlačítko myši nebo šipky | Drž pro útok zvoleným směrem |
| Mezerník při pohybu | Úskok s krátkou nezranitelností |
| 1 | Kuše pro přesné zásahy na dálku |
| 2 | Trombon se sedmi projektily na kratší vzdálenost |
| 3 | Sekáč se širokým rozmachem a krátkým krytím |
| Esc | Pauza a pokračování |
| R | Okamžitý nový běh |

Předmět sebereš dotykem uprostřed místnosti. V každém běhu je 15 vylepšení a čtyři dávky krve. Sliz zpomalí nepřátele a Mráz zdvojnásobí další zásahy zpomalených cílů. Trn dovolí střele proletět třemi cíli a Žluč při každém zásahu zraní okolí. Ozvěna při úskoku vyšle kruh střel s aktivními efekty.

## Ověření

V kořeni projektu spusť `godot --headless --script test_run.gd`. Automatický hráč bojuje na pevně vygenerované mapě. Mezi boji se přemístí na spouštěče předmětu a dveří. Test zkontroluje i pauzu, restart a porážku. Příkaz `godot forest.tscn -- --photo` uloží záběr z automaticky rozehraného souboje do `preview.png` a hru ukončí.

Modely, animace, prostředí i zvukové efekty vznikají v GDScriptu. Běh se při ukončení hry neukládá.
