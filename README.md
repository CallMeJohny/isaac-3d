# Krvavá krypta

Originální 3D roguelite pro Godot 4.8 s českým rozhraním. Otevři `project.godot` v Godotu a stiskni **F5**. Hra čeká na první pohyb nebo útok. Startovní scéna je `forest.tscn`, jejíž název zůstal z prototypu. Původní cvičná scéna `main.tscn` je zachovaná.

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

V kořeni projektu spusť `godot --headless --script test_run.gd`. Automatický hráč bojuje na pevně vygenerované mapě. Mezi boji se přemístí na spouštěče předmětu a dveří. Test zkontroluje i pauzu, restart a porážku. Příkaz `godot -- --photo` uloží záběr z automaticky rozehraného souboje do `preview.png` a hru ukončí.

Modely, animace, prostředí i zvukové efekty vznikají v GDScriptu. Běh se při ukončení hry neukládá.
