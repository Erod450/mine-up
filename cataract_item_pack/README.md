# Cataract – item pack z canvasu (20 itemů)

## 1. Kam co dát

- `effects/*.gd` → do stejné složky, kde už máš `item.gd`, `itemeffect.gd`, `statmodifiereffect.gd`.
  - `stat_modifier_effect.gd` v balíčku **nahrazuje** tvůj současný – přidal jsem jen
	`context_filter_key` / `context_filter_value` (volitelný filtr na context, default "" = chová se úplně stejně jako předtím, tvůj `ladder_boost.tres` se nerozbije).
- `tools/generate_board_items.gd` → kamkoliv do projektu, např. `res://item system/tools/`.

## 2. Ruční patch – `EffectBus.register_item()`

Threshold a toggle itemy mají vlastní stav (counter / is_active bool). Protože `Global._ready()`
loaduje itemy přes `load()` (cachované, sdílené instance), musí se Item při pickupu duplikovat,
jinak se stav bude míchat mezi jednotlivými koupenými kusy i mezi runy.

```gdscript
func register_item(item: Item) -> Item:
	var instance := item.duplicate(true) as Item
	_active_items.append(instance)

	for effect in instance.effects:
		if not _effects_by_trigger.has(effect.trigger):
			_effects_by_trigger[effect.trigger] = []
		_effects_by_trigger[effect.trigger].append(effect)

	fire("on_pickup", {"item": instance})
	return instance
```

Odstranil jsem `if _active_items.has(item): return` guard – po duplikaci by nikdy nic nechytil
(duplikát se nikdy nerovná originálu ani jinému duplikátu), takže by jen tiše nefungoval.
Nová stacking logika: koupíš item 2x → 2 nezávislé instance → 2 nezávislé countery/toggly,
což je i žádané chování (2x "za každých 10 ore +1" = dvakrát rychlejší tempo).
Otestuj si prosím, že nikde jinde na ten guard nespoléháš.

Vrácení instance (`-> Item` místo `void`) je zpětně kompatibilní – pokud návratovou hodnotu
nikde nepoužíváš, nic se nerozbije. Budeš ji potřebovat, až budeš řešit např. prodej itemu zpět.

## 3. Global.gd – přidej 2 proměnné

```gdscript
var movement_speed: float = 150.0  # dej sem hodnotu, kterou dnes máš natvrdo v Player.gd
var pierce_count: int = 0
```

## 4. Ruční zapojení (nemám přístup k těmhle skriptům, tak jen popisuju kam)

- **Player.gd** – nahraď svou natvrdo danou rychlost pohybu za `Global.movement_speed`
  (typicky v `_physics_process`, tam kde počítáš `velocity` z input směru).
- **Kód sběru kyslíku** (oxyore / kyslíkové rostliny) – přidej
  `EffectBus.fire("on_oxygen_collect", {"amount": Global.oxyore_oxygen_increase})`
  (nebo příslušnou hodnotu) – bez toho item #11 (Oxygen Tuner) nikdy nenaskočí.
- **Shop.gd** – nic přidávat nemusíš, potvrdil jsi, že nákup jde přes stejný `register_item()` →
  `on_pickup`, takže itemy "KDYŽ nakoupím" fungují automaticky.
- Nic navíc řešit nemusíš – potvrdil jsi, že `emit("stat_name", new_value)` voláš u každé
  změny každého statu (oxygen, ladder...), takže `on_stat_changed` je spolehlivý všude.
  Díky tomu jsem přehodil i **Desperate Piercer** z `on_oxygen_tick` na `on_stat_changed`,
  ať je to konzistentní pro všechny `ConditionalActiveModifierEffect` itemy.

## 5. Moje předpoklady – ověř v hraní

- `EffectBus.fire("on_ore_collect", {"ore_type": "common"/"rare", "amount": N})` – takhle to
  volám ve všech ore-based efektech. Pokud máš jiné klíče, přenastav `watch_key`/`amount_key`
  přímo v Inspectoru na resource (nemusíš sahat do kódu).
- `lava_y_location` – nevím směr osy, dal jsem kladnou hodnotu (`amount = 320.0` = 10 bloků * 32px)
  s předpokladem že "níž" = "bezpečnější" = vyšší Y (Godot konvence). Pokud se láva posune
  špatným směrem, přehoď znaménko na `amount` v `lava_reduce_*` resourcech.
- `SpeedBoostEffect` (a tím `on_speed_upgrade`) jsem dal jen na jednoduché "+shooting/+movement"
  itemy (base, on_purchase), ne na podmíněné/threshold verze – ať se combo web zbytečně
  nerozjede do nekonečna.

## 6. Jak vygenerovat itemy

1. Nahraj soubory z bodu 1–3 do projektu, nech Godot přeindexovat skripty (otevři editor).
2. Otevři `generate_board_items.gd` ve Script editoru.
3. Zkontroluj `ITEMS_DIR` / `EFFECTS_DIR` konstanty nahoře – uprav, pokud se liší od tvé struktury.
4. File > Run (Ctrl+Shift+X). V konzoli uvidíš "Hotovo - 20 itemů vygenerováno".
5. Zkontroluj `res://item system/tres/items/` a `.../effects/` – měl bys tam mít 20+20 souborů.
6. Doplň ikony/ceny/rarity podle vlastního vyvážení – dal jsem placeholder hodnoty.

---

## Návrhy dalších itemů do poolu

Drží se stejného vzoru (kombinace: ore/oxygen/ladder/lava/pierce/speed + trigger),
napojí se na existující efekt třídy bez nutnosti nové architektury:

1. **Risk Refinery** – x2 common ore KDYŽ `ladder_count <= 10` (zrcadlí Suffocating Greed,
   ale tlačí hráče spotřebovávat žebříky místo kyslíku)
2. **Backdraft** – ZA KAŽDÝCH 5x `on_take_damage` → +1 rare ore (mění utrženou ránu na zdroj,
   sedí na death-readability, protože poškození je vždy viditelný risk)
3. **Deep Breath** – dokud `oxygen <= 10` → nižší `shoot_cooldown` (panické dostřelování při
   docházejícím kyslíku, pěkně kombouje s Desperate Piercer a Suffocating Greed do jednoho
   "low-oxygen glass cannon" archetypu)
4. **Overclock** – KDYŽ `on_speed_upgrade` → -1 oxygen (drawback item: každé zrychlení tě
   stojí trochu vzduchu – zajímavý trade-off, ne jen čisté buffy)
5. **Molten Core** – KDYŽ `on_lava_decrease` → +1 pierce (rozšíří lava-drop combo rodinu i
   mimo ore)
6. **Emergency Vent** (consumable) – okamžitě +30 oxygen, `is_consumable = true` – zaplní
   díru, protože ve stávajícím poolu není žádný čistý "panic button" na kyslík

Chceš, ať tyhle taky rovnou přidám do generátoru, nebo nejdřív otestuješ základních 20?
