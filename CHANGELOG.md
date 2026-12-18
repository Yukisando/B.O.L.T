# B.O.L.T Changelog

**(Brittle and Occasionally Lethal Tweaks)**

Entries below the marker are added automatically by the release workflow from commit messages — newest first.

<!-- AUTO-CHANGELOG -->

## v8-59 (2026-12-18)

- feat: new Quests settings page (Forever), the minimap keeps your zoom
- Zone Quest Tracking (Forever): the objective tracker shows only the quests you can do in the zone you're in and follows you as you travel; quests you track by hand stay tracked everywhere
- Quest Chains (Forever): quest tooltips show "Quest chain: step 2 of 6" or that a quest isn't part of one; hold Shift for every step, done ones ticked
- Quest Items (Forever): quest items in your bags say whether a quest in your log still needs them or they're safe to discard
- The Quests modules read Questie's database (QuestieDB) and say so in the settings when it's missing
- /bolt chains shows what the quest chain tooltips see for each quest in your log
- The minimap no longer zooms back out after 20 seconds: it keeps the zoom you set, after loading screens and logins too

## v8-58 (2026-12-17)

- feat: shift-click a city in the teleport bar to cast its portal
- Mage city entries now list their portals apart from their teleports.
- Shift-click casts the portal when you know it, and the tooltip says so.
- Warspear pointed at its portal (176244) instead of its teleport (176242).

## v8-57 (2026-12-13)

- feat: clickable names in the Popups tab, friends coming online as a popup
- Names in the Popups tab carry Blizzard's player link with the line ID
- (right-click menu and report work), and Battle.net whispers now get a
- BNplayer link. Chat history keeps those lines by saving the link's text.
- New info popup: friends (Battle.net or character) coming online, on by default.

## v8-56 (2026-12-12)

- fix: your own chat lines in the Popups tab, chat stays hidden while you type
- Popups chat tab: your side of the conversation is written there too (never as a popup): whispers you send, Battle.net ones included, as "To Thrall", and your party or guild lines.
- Chat window: opening the input box no longer shows a chat tab on its own; the chat stays hidden while you type.
- Sending a message shows the chat for a second, as if you hovered it, so you see your line go out.

## v8-55 (2026-12-08)

- fix: Quest ring works with ground-targeted items, Popups tab keeps Battle.net whispers
- Quest ring: items you aim on the ground (like the Makeshift Sticking Spear) now show their targeting circle, like a click in your bags.
- Popups chat tab: Battle.net whispers now come back after a reload or login, with the friend's BattleTag name.
- Popups chat tab: it is the tab shown after login or a reload.

## v8-54 (2026-12-07)

- fix: My Damage clicks are swapped
- My Damage: left-click now switches between your spells and the whole group, right-click between this fight and the overall total

## v8-53 (2026-12-06)

- fix: Chat popups show their whole message, and the Popups chat tab no longer stays on screen
- Chat popups size themselves from the font's real line height, so the last line of a long message is no longer cut off (taller fonts like Cooldown Sans included)
- The Popups history tab no longer flashes for new lines, which kept it visible until you clicked it

## v8-52 (2026-12-04)

- fix: Retail features are back after patch 12.1.7
- Since 12.1.7, Retail was mistaken for WoW: Forever, which hid the smart teleport bar under the map and gave the minimap the Forever frame
- BOLT is now marked up to date for 12.1.7

## v8-51 (2026-12-01)

- feat: Quest Items ring, hold a key to use your quest items from an animated ring around the cursor
- Quest Items ring (Gameplay): hold its key and your usable quest items open in a ring around the cursor, the super-tracked quest's item at the top. Aim and let go to use one, or let go straight away for the first. Works in combat.
- The items swirl out around the cursor, the one you aim at grows and glows, a gold pointer follows your aim, and the item you use pops while the others fold away.
- Right-click while holding the key to dismiss the ring without using anything.
- Soft sounds while aiming and using, which can be turned off in the ring's settings.

## v8-50 (2026-12-01)

- fix: the mailbox opens your bags on the Send Mail tab, Baganator included
- Mail Address Book: your bags now open as soon as you pick the Send Mail tab, and close again when you leave the mailbox (only if BOLT opened them)
- Works with Baganator, which ignored the old way of opening the bags
- The setting is now called "Open my bags on the Send Mail tab"

## v8-49 (2026-11-29)

- feat: "Popups" chat tab to read your popups again, right-click to hide the camp panel
- New History tab for Chat Popups: a docked "Popups" chat tab keeps every popup, with the time, so you can read them again after they fade
- Whispers and group chat show as [Whisper] Name: message, the name clickable; info popups show their icon and one line per gain
- The Popups tab gets nothing else from the chat, keeps its last lines after a reload, and can be turned off in Edit Mode or on the settings page (Social)
- Camp panel: right-click anywhere on it to hide it until you leave that camp; left clicks still go through to the world

## v8-48 (2026-11-26)

- feat: mail address book, pin addon buttons to the minimap bar, pet mode for the Attack Key
- New Mail Address Book: at a mailbox your bags open, and the last 5 characters you sent mail to sit beside the Send Mail tab; click one to fill the To field, right-click to take it off
- The recent mail list is shared by all your characters
- Minimap: drag an addon button from the drawer onto the button bar to pin it at the far end, drag it off to put it back
- Pinned buttons keep all their own clicks and are the same on every character
- Attack Key: new Pet mode choice, Assist, Defensive, or leave the pet's mode alone (your old Assist setting carries over)

## v8-47 (2026-11-25)

- feat: chat window rebuilt, smaller chat text, tracker background fix
- Chat text has room inside its frame and never runs under the border or the tabs
- Tabs are clean outlines standing on the chat frame, labels centered, no more Blizzard tab art showing through
- The combat log's filter bar sits inside the chat frame and its tabs keep a normal size
- The scroll-to-bottom arrows sit inside the frame's corner
- Input box on top follows the tabs, stays on top after a reload, and no longer catches clicks above the tabs while you're not typing
- New: chat text size down to 8 (the tab menu stops at 12) and room between lines, in Edit Mode and the settings page
- Darker chat background on hover and brighter restored lines, easier to read
- Fixed: the objective tracker could get a fully dark background after it opened again

## v8-46 (2026-11-23)

- feat: smoother chat frame, chat options in Edit Mode, Sit button at camp
- The chat's bronze frame now curves smoothly into each tab, and tab labels sit centred in a darker box so they're easy to read
- Unselected chat tabs no longer fade out while the chat shows
- Edit Mode: BOLT's frames no longer show X/Y position boxes; drag them to move
- Edit Mode: the chat window lists all its options (clean window, messages on hover, buttons, input box, history, Battle.net notifications, copy chat, sound and popups)
- Edit Mode: Chat Popups can be made click-through, My Damage can hide Blizzard's meter window, Party frames can turn class-coloured names on
- Camp panel: a Sit button, and one bar for the warm-up, then the benefits' time left

## v8-45 (2026-11-22)

- fix: no more gaps between letters in the combat text above you
- Combat text ("Mana Low", spell names) now uses the same tight Cooldown Sans as the damage numbers

## v8-44 (2026-11-22)

- feat: chat window in a native bronze frame that wraps around its tabs
- The chat's hover background now sits in the minimap's bronze frame, with each tab framed to match
- Chat windows keep the font size you picked after a relog
- No more wide gaps inside words in the combat text above you (Cooldown Sans)

## v8-43 (2026-11-22)

- fix: tighter Cooldown Sans damage numbers, no more squares on action buttons
- Damage numbers in Cooldown Sans use a tighter version of the font, without the wide gaps between digits
- The range dot on action buttons (and a few other simple symbols) no longer shows as a square with Cooldown Sans
- Settings lists show "Everywhere" or "All" when every entry is ticked, instead of "Nothing" or "None"

## v8-42 (2026-11-22)

- feat: pick where Cooldown Sans is used
- Cooldown Sans Font: choose where it goes (interface, chat, nameplates, names above characters, damage numbers, combat text above you)
- Cooldown Sans no longer replaces other addons' fonts, so their symbols stop showing as squares
- The combat text above you ("Mana Low", incoming damage) no longer has big gaps between letters
- Damage numbers and names above characters switch after logging out to the character list and back in
- New /bolt font command shows which font the damage numbers and names were told to use

## v8-41 (2026-11-22)

- feat: Cooldown Sans font for the whole game
- New Cooldown Sans Font option (Interface settings, on by default): every text in the game, chat, tooltips, unit frames, nameplates and damage numbers, in ColdSnap's own easy-to-read rounded typeface
- Chat popups no longer error when the previous popup came from an instance with a hidden sender name
- Chat popups size themselves to their text, so lines no longer spill out of the box

## v8-40 (2026-11-21)

- feat: Attack Key (was Wand & Pet Attack Key) swings in melee range for hunters
- Attack Key: the Wand & Pet Attack Key is now called Attack Key; your keybind and settings carry over
- Attack Key: on a hunter it starts a melee swing when the enemy is too close for Auto Shot, and Auto Shot when it is far enough

## v8-39 (2026-11-21)

- feat: the Wand & Pet Attack key starts Auto Shot for hunters
- Wand & Pet Attack Key: on a hunter it starts Auto Shot with your bow or gun instead of a wand's Shoot, along with sending your pet in

## v8-38 (2026-11-21)

- feat: Campfire benefits panel, guild chat popups, auto-thank and My Damage fixes
- Campfire: the camp bar, drawer, Sit button and right-click-to-sit are gone; near a campfire, a small panel in the My Damage style lists the camp benefits resting there gives you
- Campfire: it counts down the minute of warming up while you sit, then shows the benefits' time left; click-through, hidden in combat, width and opacity in Edit Mode
- Chat Popups: guild chat now pops up like party chat (on by default; untick Guild in the Chat Popups settings to stop it)
- Auto-thank no longer thanks heals that leave a buff (Renew, Rejuvenation, Power Word: Shield...), only real buffs of a minute or more
- My Damage: switching to the group view no longer throws a Lua error when the game hides a player's spec icon; the class icon shows instead

## v8-37 (2026-11-21)

- fix: a chat window tucked past the screen edge stays there after a reload
- Chat: if you dragged the chat window partly off screen in Edit Mode, it now stays there after a reload or login instead of being pushed back onto the screen
- My Damage: one opacity for the panel in and out of combat (default 80%), and its bars are drawn at full strength

## v8-36 (2026-11-21)

- feat: My Damage group view and overall total, FPS and speed on the minimap, Retail polish
- My Damage: left-click switches between this fight and the overall total, right-click between your spells and the whole group (one row per player, in class colours)
- My Damage: opacity slider and a Click-through option in its Edit Mode dialog, and no more X/Y boxes there
- Minimap: the FPS counter sits faded next to the clock and your movement speed in the bottom-left corner, both switched on from the Minimap's Edit Mode dialog
- Minimap: a little more room right of the clock, coordinates tucked closer to the corner, and no add-on count under the cog
- Personal Resource Display: the out-of-combat opacity now also works when its Visibility is set to Always
- Game menu buttons use the round minimap ring on Retail too (grey there), and the reload gear no longer shows a square

## v8-35 (2026-11-20)

- docs: screenshots in the README
- README: screenshots of a clean BOLT screen, Quick Feed, the Edit Mode panel and the settings page

## v8-34 (2026-11-20)

- docs: new README, ready for WoW: Forever and Retail
- README: rewritten so it's clear what you get: which game versions are supported, a section for what's new on WoW: Forever, a three-step getting started and every feature in short

## v8-33 (2026-11-20)

- fix: a minimap tucked past the screen edge stays there after a reload
- Minimap: if you dragged it partly off screen in Edit Mode, it now stays there after a reload or login instead of being pushed back onto the screen

## v8-32 (2026-11-20)

- feat: pet mood in the Quick Feed tooltip
- Quick Feed: hovering the pet bar now shows your pet's mood (Happy, Content, Unhappy) on the right of the food line, in the bar's mood colour

## v8-31 (2026-11-20)

- feat: quick-feed your hunter pet from the pet bar, plus swing, totem, party and campfire updates
- Quick Feed (Personal Resource Display, hunters): while your pet is content or unhappy, the pet bar pulses softly and left-clicking it feeds your pet the cheapest food it eats from your bags, without opening them; Shift + left-click feeds it any time; hover for the food it will use; out of combat only, turn it off in Edit Mode under the pet health bar
- Edit Mode: B.O.L.T's extra settings for Blizzard frames now sit beside the Edit Mode window instead of under the frame's settings, so long lists like the Personal Resource Display's stay fully on screen
- Campfire: hovering a campfire shows the interact cursor with "Right-click to sit" beside it, and a quick right-click sits you down by the fire; turn it off in the camp bar's Edit Mode options
- Totem Timers (new, Personal Resource Display): your hunter's hawk and other totem summons show as small round nodes centred above the pet bar, in the game's own totem ring, with a radial sweep counting down their time; hover a node for its tooltip
- Totem Timers: the hawk node shows on WoW: Forever, which hides totem details from addons; the node follows the game's own totem updates and countdown instead
- Party Class Colors (new): party members' names take their class colour on both the classic and raid-style party frames
- Swing Timer (was Ranged Attack Timer): on WoW: Forever it reads the game's own swing timer, so it times your main hand, off hand and ranged attacks, for every class
- Swing Timer: on the Personal Resource Display, main hand and ranged sweep across the health bar and the off hand across the power bar; floating, the off hand is a thin bar under the main one
- Swing Timer: Blizzard's own swing timer bars are turned off while B.O.L.T's is on, so you don't see both

## v8-30 (2026-11-17)

- feat: clickable pet bar, target and target-of-target bars, ranged timer on the health bar
- Pet health bar: click it like the Pet Frame (left-click targets your pet, right-click opens its menu); hovering shows its percentage and health and brings a faded Personal Resource Display back in full
- Target Bars (new, Personal Resource Display): your target's health under the power bar in the same style as the pet bar, red for enemies, class colour for players
- Your target's target shares that row in its last third when it's someone other than you; otherwise the target bar takes the whole row
- Click the target bars like unit frames and hover them for their numbers; each can be turned off in Edit Mode
- Ranged Attack Timer: on the Personal Resource Display it is now a faint light sweep across your health bar instead of a bar of its own

## v8-29 (2026-11-17)

- feat: info popups for skill ups, pet abilities, money and more, softer cheetah chime
- Info Popups (new, Chat Popups): thin one-line strips in the popup box for skill ups ("Bows 138 (+1)"), your pet learning an ability, level ups, money gained or spent, reputation, experience and new spells
- Each info popup is its own setting under Social > Chat > Info popups; money, experience, reputation and skill ups add up into one strip while it is on screen
- The Aspect of the Cheetah warning now plays a soft chime instead of the minimap ping sound

## v8-28 (2026-11-16)

- fix: pet health bar shows your pet's mood
- The pet health bar now takes your hunter pet's mood as its color: green when happy, amber when content, red when it's unhappy and needs feeding. It replaces the thin line above the bar
- Fixed: pet happiness never showed on WoW: Forever

## v8-27 (2026-11-16)

- feat: hide Battle.net notifications
- Chat: Battle.net notifications (friend online or offline, broadcasts, friend requests) are hidden, with no sound. Turn it off in Social > Chat to get them back

## v8-26 (2026-11-16)

- fix: double-click fishing rebuilt, ammo count, friendly target plate, tracker fold fix
- Double-Click Fishing works again: a double right-click on the world casts Fishing even when the mouse doesn't move between the clicks
- New /bolt fish command shows why the last right-click did or didn't ready Double-Click Fishing
- Ammo Count (new, resource display): each shot briefly shows how many arrows or bullets you have left, orange under 300 and red under 150
- Friendly Target Plate (new, Nameplates): a friend you target gets their nameplate with health, other friendly nameplates stay hidden (not in instances)
- Fixed: folding the objective tracker could break it in instances

## v8-25 (2026-11-16)

- feat: chat shows only on hover, click-through popups, quieter cheetah hint, pet assist
- Chat messages show only while the mouse is over the chat or you type; new ones reach you through the popups
- Chat Popups are click-through by default; turned off, left-click replies in that chat and right-click whispers the sender of a group message
- The Aspect of the Cheetah warning is now a quiet gold hint with one soft ping instead of a raid warning
- The wand and pet attack key also puts your pet in Assist mode (setting, on by default)

## v8-24 (2026-11-16)

- feat: objective tracker stays collapsed, simpler camera distance
- All Objectives stays collapsed after a reload or relog when you collapsed it (every character)
- Max Camera Distance sets the zoom-out right at login, without the delay

## v8-23 (2026-11-15)

- feat: Chat section, a quiet Blizzard chat window to replace chat addons
- New Chat section in Social: the chat window, the sound on new messages and the popups in one place
- Clean chat window: no borders, tab backgrounds or scroll bar; tabs and a soft background fade in together while the mouse is over it
- Chat buttons (menu, channels, voice, social) hidden
- Input box only while typing (Blizzard's IM style), and an option to put it above the window
- The last 100 lines of each tab come back after a reload or login
- Copy chat: right-click a tab or type /copychat to copy a tab's text
- Edit Mode: the chat window can join a fade group (stays shown while you type) and, like the minimap, go past the screen edges
- Chat Popups ignore your own messages, in dungeons and raids too
- With Chattynator on, the chat window is left alone

## v8-22 (2026-11-15)

- feat: Chat Popups for whispers and party chat
- New Chat Popups (Social): whispers and party chat also show as small Blizzard-style popups so you don't miss them
- More lines from the same person stay in one popup; hover to keep it up, left-click to reply, right-click to close
- Pick which chats pop up (whisper, Battle.net whisper and party by default; instance, raid and guild optional)
- Edit Mode: move the box, stack up or down, how many show at once, how long they stay and their width

## v8-21 (2026-11-15)

- feat: My Damage panel, unit frame bars like the resource display, first names only
- New My Damage panel: your rank in the group, your dps and your own spells and pets, best first; it replaces Blizzard's damage meter window (setting) and moves in Edit Mode
- Unit frame health and power bars use the Personal Resource Display's bar look, fitted inside their borders with soft ends
- Unit frames show first names only

## v8-20 (2026-11-15)

- feat: unit frame bars fill their whole slot
- Health and power bars on the player, target, focus, target of target, pet and party frames fill their slot right up to the border, without dark shading at the ends
- Thank Your Buffers no longer thanks anyone inside dungeons, raids, battlegrounds or arenas
- Selecting a frame in Edit Mode during combat no longer causes a blocked-action error

## v8-19 (2026-11-14)

- feat: cheetah warning for hunters in combat

## v8-18 (2026-11-14)

- fix: double-click fishing casts on the second click's release, camera zoom defers to DynamicCam

## v8-17 (2026-11-14)

- feat: fade groups for auto-hide, max camera distance
- Auto-hide UI is now four fade groups: each frame (every action bar, micro menu, bags, XP bar,
-   buffs, unit frames, quest tracker, minimap...) joins one group or none, and each group has its
-   own conditions (mouse over, combat, target kind, in a group, in an instance, not while mounted)
-   and opacity. Edited on the settings page or from any frame in Edit Mode; old setups carry over.
- New Max Camera Distance module (on by default): sets the highest camera zoom-out the client
-   accepts, once per login or reload.

## v8-16 (2026-11-12)

- feat: nameplate DoT overlay, wand key starts the wand again, sell-list coin shows in bags
- DoT overlay (WoW: Forever, nameplates): a striped shield over an enemy's health bar shows the damage your DoTs and your pet's DoTs will still deal; it turns gold when they'll kill it on their own. Optionally counts a DoT only after its first tick. Both colors can be changed, and /bolt dots lists what it counts on your target
- Wand & Pet Attack Key: the wand starts shooting again along with your pet attacking (before, only the pet attacked), and the key acts once per press
- Auto Sell: the coin on items in your sell list shows again in your bags, Baganator included
- Settings: opening BOLT's settings in combat no longer gets blocked; they open as soon as combat ends

## v8-15 (2026-11-12)

- feat: pet damage share after combat, same-spot double-click fishing, wand key always sends your pet
- Pet damage share (new, resource display): when a fight ends, a percentage fades in next to the pet health bar for a few seconds, showing how much of your damage your pets dealt. Toggle it in the display's Edit Mode panel
- Double-Click Fishing: a double-click now casts even when the mouse doesn't move between the clicks
- Double-Click Fishing: only casts with a fishing rod equipped
- Wand & Pet Attack Key (renamed from Shoot Wand Key): the key now always sends your pet to attack as well; the separate pet option is gone

## v8-14 (2026-11-11)

- feat: pet happiness line, right-click menu fixes, Auto Party Chat and fishing tweaks
- Pet happiness (new, resource display): a thin line above the pet health bar shows your hunter pet's mood: faint green when happy, amber when content, pulsing red when it needs feeding. Toggle it in the display's Edit Mode panel
- Fixed: spells cast from the resource display's right-click menu were blocked (ADDON_ACTION_FORBIDDEN)
- Fixed: the resource display could fail to show in combat (ADDON_ACTION_BLOCKED on PersonalResourceDisplayFrame:Show)
- Auto Party Chat: joining a group now switches the chat box even from a whisper or a channel; leaving only puts Say back if it was still on the group. Text you're typing is never redirected
- Double-Click Fishing: a second click at the exact same spot now casts too, and the double-click window is a little longer

## v8-13 (2026-11-10)

- fix: auto-thank error on secret aura data, pet health bar on by default
- Fixed: auto-thank for buffs could throw an error when the game marked buff data as secret (seen outside combat too); those updates are now skipped
- Personal Resource Display: the pet health bar is now on by default, including for layouts saved before this update

## v8-12 (2026-11-10)

- feat: Auto Party Chat, UI setup saved per Edit Mode layout, double-click fishing fix
- Auto Party Chat (new, Social): joining a group switches the chat box to Party, Raid or Instance chat; leaving puts it back on Say. Guild, whispers and custom channels are left alone
- Edit Mode: your UI setup is now saved with each Edit Mode layout and shared by all your characters: positions, every Edit Mode option and whether the UI modules are on. Switching layout switches it too; a new layout starts as a copy of the current one
- Fixed: the camp bar forgot its position (like "Above the minimap") when you changed character
- Fixed: Double-Click Fishing didn't cast. A quick right-click on the world now readies it, and the second click casts Fishing
- New installs start with Unit Frames, Minimap, Tooltips, Ranged Attack Timer, Nameplates, Party Frames Center Growth, Game Menu, Wowhead Links and Key Share on
- The minimap tracking menu now only lists Ranged Attack Timer, Auto-hide UI, Game Menu, Auto Sell, Campfire, Auto Rep Switch, Skyriding Controls, Chat Notifier, Key Share and Achievement Tracker

## v8-11 (2026-11-09)

- feat: pet health bar on the Personal Resource Display
- Personal Resource Display: a half-height pet health bar on top of your health bar, in the display's own gold-bordered style (Edit Mode: select the Personal Resource Display, tick Pet health bar)

## v8-10 (2026-11-09)

- feat: Edit Mode support, camp bar, Player & Target Frames, minimap screen edge, Goodbye emote
- Edit Mode: select a Blizzard frame (Player, Target, Personal Resource Display, Minimap, action bars, bags, micro menu, XP bar, buffs, quest tracker, cast bar, focus, pet, party) and a B.O.L.T block lists what BOLT can do to it
- Edit Mode: BOLT's own frames (camp bar, floating ranged timer) move like Blizzard's, saved per layout
- Settings page now only turns these modules on and off, with an "Open Edit Mode" button
- Player & Target Frames replaces Immersive Mode: hide either frame and pick when it comes back (in combat, with a target, on mouse hover); your Immersive setup carries over
- Target options are a choice: any target, attackable or not attackable (frames, Personal Resource Display, Auto-hide)
- Campfire (WoW: Forever): a slim camp bar beside the minimap with a drawer for benefits and camp gear, Place and Craft buttons, and a ready alert when Camp Benefits lands
- Minimap: the empty space around it can go past the screen edge so the map sits snug in the corner (/bolt edge)
- Ranged attack timer can float on its own, with its width set in Edit Mode
- Roleplay: Goodbye emote keybind

## v8-9 (2026-11-08)

- feat: Everyday emote keybinds, thank players who buff you, fishing and nameplate fixes
- Roleplay: Hello, Thanks and Sit keybinds in the Roleplay settings, no Total RP 3 needed
- Roleplay: automatically /thank players who buff you (on by default, out of combat, once a minute per player)
- Double-Click Fishing now casts again (the second click did nothing with "cast on key down" on)
- Nameplates: fixed an interrupt cue error on some enemy cast bars
- Nameplates: the range dot sits higher and checks your spellbook spell, fixing a wrong red dot on shamans
- New /bolt range command shows what the range dot checks on your target

## v8-8 (2026-11-07)

- feat: Camp panel for campfires, Double-Click Fishing
- Campfire Rest (WoW: Forever): the sit prompt is now a camp panel on the right of the screen, across from your party frames
- Campfire Rest: click the panel's title to fold it to one line, right-click to hide it until the next fire
- Campfire Rest: a Sit button, a countdown to Camp Benefits and an In range / Too far badge that learns where the fire warms you
- Campfire Rest: sits down again on its own where the fire warmed you, when it would gain you something
- Campfire Rest: lists your active camp benefits and the time left
- Campfire Rest: your camp gear in one list, click to place it or craft it (BOLT knows every camp recipe)
- Campfire Rest: /bolt camp shows what the panel sees
- Double-Click Fishing: double right-click on the world to cast Fishing

## v8-7 (2026-11-06)

- feat: Shoot Wand Key, fix for the Personal Resource Display fade error
- Shoot Wand Key (WoW: Forever): one key targets the enemy under the mouse, sends your pet in and starts wand Shoot
- Immersive Mode: fixed an error that repeated every frame while the Personal Resource Display was faded

## v8-6 (2026-11-06)

- feat: Campfire Rest, Personal Resource Display fade and menus, clearer resting Zzz
- Campfire Rest (WoW: Forever): while you have the Campfire Nearby buff, a prompt offers to sit by the fire
- Immersive Mode: the Personal Resource Display also shows while you have an attackable target
- Immersive Mode: the Personal Resource Display fades to its own opacity out of combat (10% by default) and shows in full on hover
- Immersive Mode: right-click the Personal Resource Display for your menu, Shift + right-click for your target's
- Minimap: the resting Zzz in the day/night dial is bigger, at full strength and shadowed

## v8-5 (2026-11-06)

- fix: Auto Sell works with Baganator and at every merchant, range dot sits higher
- Auto Sell: Alt + right-click now works on every bag button, including Baganator's
- Auto Sell: junk and listed items are sold reliably when a merchant opens, also with addons that change the merchant window
- Nameplates: the range dot sits a little higher above the health bar

## v8-4 (2026-11-06)

- feat: Auto Sell, Tooltips, nameplate range dots, bare tracking spyglass
- Auto Sell (opt-in, Quality of Life): sells every grey item and everything on your sell list when you open a merchant, then prints the total in chat
- Auto Sell: Alt + right-click an item in your bags to add it to the sell list or take it off; the list is shared by all your characters, listed items show a coin on their bag slot (Blizzard bags and Baganator), and the settings have a Clear Sell List button
- Tooltips (opt-in, Interface): see-through black background instead of Blizzard's dark blue, and no health bar under unit tooltips
- Nameplates: the range hint is now a small dot at the top left of the health bar instead of darkening it: dark red out of reach, yellow in melee range for hunters (too close to shoot), none in reach
- Minimap on WoW: Forever: the tracking button shows the bare spyglass without its black disc
- Ranged Attack Timer: sits under the Personal Resource Display in the same style, or floats below your character when that display is off

## v8-3 (2026-11-06)

- feat: square Minimap, Immersive Mode, Ranged Attack Timer, Nameplates overhaul
- Settings: a new Interface page gathers everything that changes how the UI looks (Unit Frames & Cast Bars, Minimap, Immersive Mode, Ranged Attack Timer, Nameplates, Auto-hide UI, Party Frames Center Growth); Game Menu, Auto Rep Switch, Smart Teleport and Saved Instances moved to a new Quality of Life page
- Minimap (opt-in): square map framed with Blizzard's own minimap art (bronze on WoW: Forever); zone name and clock in a title bar; tracking, calendar, mail, expansion summary, instance difficulty, addon list (a settings cog) and an addon button drawer (three dots) in one bar at the bottom, under the title, or as a left/right column; coordinates inside the map; optional mouse-wheel zoom that zooms back out after 20 seconds
- Minimap on WoW: Forever: the day/night dial moves into the map's corner and shows the player frame's Zzz while you're resting
- Immersive Mode (opt-in): hides the player and target frames and turns on the Personal Resource Display; off brings them back. Also in the minimap tracking menu
- Ranged Attack Timer (opt-in, hunters; on WoW: Forever also wand users): a thin bar under the Cooldown Manager that fills between automatic shots
- Nameplates: target emphasis, unit-frame bar art, an interrupt cue (outline and your interrupt's icon when the cast can be interrupted and your interrupt is ready) and a subtle darker bar for enemies out of reach, on top of the mana-user colors
- Auto-hide UI: the main action bar, micro menu and bags now show together as one strip; other action bars are their own group
- Settings stay in sync when a module is toggled from the tracking menu or /bolt toggle
- "UI Revamp" is now called Unit Frames

## v8-2 (2026-11-05)

- feat: UI Revamp and Auto-hide UI modules, WoW: Forever fixes
- UI Revamp (opt-in): portrait-less player, target, focus, target of target, pet and party frames drawn with Blizzard's own frame art (Forever's c60 art on Forever); the frame stretches over the portrait, the bars widen and fill flush to the borders, the level sits in Blizzard's level circle, and elite/rare dragons wrap the end of the target frame
- UI Revamp: cast bars show the spell name on the bar instead of in a strip underneath; the reaction-colour strip behind target names is gone
- Auto-hide UI (opt-in): action bars, micro menu and bags, experience bar, buffs, debuffs, unit frames, quest tracker, minimap and minimap buttons fade in on hover, with a target or in combat, and stay hidden while mounted or on a flight path unless in combat; always shown in Edit Mode, action bars also while dragging a spell or item; adjustable opacity while hidden
- Game menu round buttons use the native minimap-style ring on WoW: Forever
- Fixed: the game menu said "Leave Delve" on WoW: Forever, and its buttons broke there because the loot specialization button errored (now hidden on Forever)
- Fixed: the raid marker button was blocked by the game; it now uses Blizzard's secure raid-marker action (not available while in combat)
- WoW: Forever is detected from the client version; toy, mount-copy, countdown and Transmog Presets features hide where the game lacks them
- Settings: multi-select dropdowns and Blizzard's own slider for the new modules

## v8-1 (2026-11-01)

- fix: Skyriding keys no longer get stuck turning after landing mid-turn
- While A/D (or W/S with pitch control) is held, the key overrides now wait until you release it before switching, so the release reaches Turn/Pitch and the movement stops. Taking off while holding a key no longer leaves you strafing either
- Landing in combat can't be handled that way (addons can't change bindings in combat); a stuck key there is detected and fixed by tapping it once after combat
- Fixed the remap never applying in v8-0: the secure snippet couldn't read the key list because its attribute names started with "_"

## v8-0 (2026-11-01)

- refactor: overhaul for Midnight 12.1.5 and WoW: Forever [major]
- Supports Midnight 12.1.5 (120105) and WoW: Forever (16001) from one TOC; modules that need modern-only systems (Skyriding, Key Share, Smart Teleport, Achievement Tracker) hide themselves on Forever
- Skyriding now switches key overrides through a secure state driver, so A/D and W/S return to normal the moment you land, even in combat
- Settings rebuilt from declarative tables on non-deprecated templates; the settings page now appears in Options without typing /bolt first
- Admin panel and hardcore/dismount chat triggers work again; settings are saved account-wide and the password typed in chat is no longer sent to the channel
- Transmog Presets ported to Midnight's outfit API: presets are staged in the transmog window and confirmed with Blizzard's Apply button
- Auto Rep Switch uses FACTION_STANDING_CHANGED, so it also works in instances and detects every gain (not only rank-ups)
- Achievement Tracker no longer hitches (time budget was 500 ms per frame instead of ~2 ms) and can't get stuck after a scan error; un-ticking Exploration now persists
- Toy picker restores your Toy Box filters after scanning instead of changing them
- Wowhead links cover toys, mounts, auras, currencies, NPCs, quests and achievements, use the Forever database on Forever, and only claim Ctrl+C if it is unbound
- Smart Teleport works again after being disabled and re-enabled
- Fixed: settings that defaulted to true could not be turned off; Copy Target Mount wrongly reported uncollected mounts; Edit Mode switching no longer taints Edit Mode; missing TRP3 keybinding name
- Shared helpers for dialogs, chat sending and the game menu watcher; removed dead code

## v7-30 (2026-06-12)

- fix: dispatch package workflow from release so CurseForge upload isn't skipped
- The packager skips branch-push builds whose HEAD commit is tagged
- ('Found future tag'), so packaging in the same push-triggered run never
- uploaded. The release workflow now triggers the package workflow via
- workflow_dispatch, which the packager accepts.

## v7-29 (2026-06-12)

- chore: test automated release pipeline (changelog + CurseForge upload)

## v7-28 (2026-06-05)

- feat: Add OOC Edit Mode profile selection and update roleplay configuration

## v7-27 (2026-06-03)

- feat: Add roleplay configuration options for TRP toolbar visibility and Edit Mode profile selection

## v7-26 (2026-05-29)

- feat: Add Total RP 3 integration with toggle for RP status and update Skyriding module

## v7-25 (2026-05-16)

- refactor: Remove Smart Ground Mount module and update related configurations

## v7-24 (2026-05-04)

- feat: Update Skyriding module with always-on controls and improved usability features

## v7-23 (2026-05-03)

- refactor: Simplify Skyriding module logic and improve state management

## v7-22 (2026-05-02)

- feat: Add option to require mouse button for Skyriding activation and update UI accordingly

## v7-21 (2026-05-02)

- feat: Add auto-roulette functionality to KeyShare module for random keystone selection

## v7-20 (2026-05-02)

- feat: Add Smart Ground Mount module to summon ground-only mounts in no-fly zones

## v7-19 (2026-05-01)

- feat: Remove InCombatLockdown checks from GameMenu buttons for improved usability

## v7-18 (2026-04-29)

- feat: Add middle-click functionality for dialog audio toggle in volume button

## v7-17 (2026-04-28)

- feat: Add Character Snapshot module with JSON export functionality

## v7-16 (2026-04-24)

- feat: Improve player speed retrieval with error handling for GetUnitSpeed

## v7-15 (2026-04-22)

- Bump verison

## v7-14 (2026-04-10)

- feat: Enhance Battle Rez module with event handling and UI updates for Mythic+ tracker

## v7-13 (2026-04-09)

- feat: Refactor Battle Rez module and enhance Wowhead Link functionality

## v7-12 (2026-04-08)

- feat: Enhance cooldown management for buttons in various modules

## v7-11 (2026-04-04)

- feat: Add Sound Muter module with management popup for muting sound IDs

## v7-10 (2026-04-03)

- feat: Add Battle Rez Counter module and integrate Loot Spec button in Game Menu

## v7-9 (2026-03-31)

- feat: Update keystone link description and enhance KeyShare module functionality

## v7-8 (2026-03-30)

- feat: Add Admin section with button to show password popup in Config module

## v7-7 (2026-03-29)

- feat: Integrate minimap tracking menu for module toggles in Core and remove from AchievementTracker

## v7-6 (2026-03-29)

- feat: Add KeyShare module to link current Mythic+ keystone in chat

## v7-5 (2026-03-29)

- feat: Refactor Config module to improve panel management and section handling

## v7-4 (2026-03-19)

- feat: Add option to close game menu on cast in Playground module and update related configurations

## v7-3 (2026-03-18)

- feat: Remove Sound Muter module and related configurations to streamline functionality

## v7-2 (2026-03-17)

- feat: Implement delayed initialization for modules after player login to reduce UI taint risk

## v7-1 (2026-03-17)

- feat: Delay module initialization until after player login to prevent UI taint issues

## v7-0 (2026-03-17)

- feat: Implement QueueReapplyBurst function for improved party frame updates and integrate with EditModeUnitFrameSystemMixin [major]

## v6-13 (2026-03-17)

- feat: Add Party Frames Center Growth module to enhance party frame alignment and dynamics

## v6-12 (2026-03-17)

-  GameMenu functionality with volume settings

## v6-11 (2026-03-17)

- feat: Enhance database initialization and configuration handling for nameplates and modules

## v6-10 (2026-03-15)

- feat: Add Druid support to Skyriding Module and enhance drawer handling in SmartTeleport module

## v6-9 (2026-03-14)

- feat: Enhance module initialization and Game Menu handling to improve stability and performance during combat

## v6-8 (2026-03-14)

- feat: Update version to 2.5.1 and enhance compatibility with Midnight (12.0) by adjusting API usage and improving event handling across modules

## v6-7 (2026-03-14)

- feat: Update button creation in GameMenu to avoid taint issues and improve event handling in NameplatesEnhancement for better performance

## v6-6 (2026-03-14)

- feat: Improve UI panel handling in GameMenu and SmartTeleport modules to prevent taint issues

## v6-5 (2026-03-14)

- feat: Improve Game Menu positioning and enhance interrupt handling for nameplates

## v6-4 (2026-03-13)

- feat: Simplify nameplate color application by removing recursion and enhancing mana color handling

## v6-3 (2026-03-13)

- feat: Refactor interrupt handling and nameplate color application for improved performance

## v6-2 (2026-03-13)

- feat: Add interrupt warning feature to nameplates with customizable color and cooldown tracking

## v6-1 (2026-03-13)

- feat: Add instance-only mode for nameplate coloring and update descriptions

## v6-0 (2026-03-13)

- [major] new nameplate module

## v5-37 (2026-03-13)

- feat: Add Recent Sounds feature to Sound Muter for easy access to last played sounds

## v5-36 (2026-03-13)

- feat: Refresh sound muter list on module enable and during configuration updates

## v5-35 (2026-03-12)

- feat: Add Sound Muter module to mute specific sound IDs with UI management

## v5-34 (2026-03-12)

- FIXED VOLUME RESET

## v5-33 (2026-03-11)

- feat: Update volume control persistence to use global database for preMuteVolume

## v5-32 (2026-03-11)

- feat: Update map IDs for Silvermoon, The Arcantina, and Quel'Thalas in SmartTeleport module

## v5-31 (2026-03-10)

- feat: Limit displayed teleport suggestions to a maximum number of icons

## v5-30 (2026-03-09)

- feat: Add new teleport locations and update spell/item IDs in SmartTeleport module

## v5-29 (2026-03-09)

- feat: Enhance volume control persistence and update display on volume change

## v5-28 (2026-03-08)

- feat: Adjust achievement tracker UI spacing and close dropdown on selection

## v5-27 (2026-03-08)

- feat: Add "None" option to deselect all tracked achievement categories in the configuration UI

## v5-26 (2026-03-08)

- feat: Add achievement category tracking and rescan functionality in the configuration UI

## v5-25 (2026-03-07)

- Update after .git recovery

## v5-24 (2026-02-27)

- feat: Enhance chat functionality with safe message sending and update teleport pin template

## v5-23 (2026-02-22)

- refactor: Remove Teleports Data Provider, Pin Mixin, and Secure UI modules

## v5-22 (2026-02-22)

- feat: Expand Smart Teleport Suggestions with additional Hero's Path locations

## v5-21 (2026-02-21)

- feat: Add Teleports Data Provider, Pin Mixin, and Secure UI modules

## v5-20 (2026-02-20)

- feat: Add new sound options to Chat Notifier module

## v5-19 (2026-02-19)

- feat: Replace channel checkboxes with a multi-select dropdown in Chat Notifier configuration

## v5-18 (2026-02-15)

- feat: Remove Smart Teleport Suggestions binding and related localization entries

## v5-17 (2026-02-13)

- feat: Add circular border to icon buttons for improved aesthetics

## v5-16 (2026-02-08)

- feat: Implement account-wide module state management and migration from old profile system

## v5-15 (2026-02-08)

- feat: Add multi-select dropdowns for dismount and hardcore channels in admin panel

## v5-14 (2026-02-08)

- Teleport popup no longer prepopulates with keybind letter

## v5-13 (2026-01-31)

- feat: Add PetJournal to Lua diagnostics globals and improve error handling in Wowhead link module

## v5-12 (2026-01-31)

- feat: Enhance Wowhead link functionality to support spell links and improve item ID parsing

## v5-11 (2026-01-31)

- feat: Enhance item retrieval functionality with additional tooltip and frame checks

## v5-10 (2026-01-31)

- feat: Refactor teleport functionality to use secure pins for direct teleportation and update related UI components

## v5-9 (2026-01-31)

- feat: Enhance item retrieval functionality with additional tooltip and frame checks

## v5-8 (2026-01-30)

- Refactor teleport pin implementation and add secure teleport functionality

## v5-7 (2026-01-30)

- feat: Implement secure teleport confirmation popup and refactor teleport handling

## v5-6 (2026-01-30)

- feat: fixed teleport not visible

## v5-5 (2026-01-29)

- feat: Add warning for empty toy list after population attempts

## v5-4 (2026-01-29)

- feat: Add edit mode for teleport pins allowing users to add/remove pins and update UI accordingly

## v5-3 (2026-01-29)

- feat: Update teleport pin functionality with improved visibility and interaction handling

## v5-2 (2026-01-29)

- feat: Enhance packaging workflow with dynamic release type input and remove redundant package job

## v5-1 (2026-01-29)

- feat: Implement teleport functionality with UI options and map integration - Added teleport management UI and functionality - Created Data Provider for WorldMap pins - Introduced TeleportData.lua for default teleport locations - Added TeleportPins.xml for pin templates - Refactored Config and Teleports modules for improved handling - Enhanced teleport list management with user-added entries

## v5-0 (2026-01-29)

- feat: Add teleport management UI and functionality

## v4-28 (2026-01-25)

- Refactor workflow triggers: change package.yml to use workflow_dispatch and update release.yml for version output handling

## v4-27 (2026-01-24)

- Enhance Game Menu and Config: improve panel visibility handling and suppress immediate OnShow behavior

## v4-26 (2026-01-24)

- Enhance Game Menu functionality: add loading completion checks and ensure widgets are hidden when not shown

## v4-25 (2026-01-23)

- Update BOLT.toc

## v4-24 (2026-01-23)

- Refactor release workflow: rename job and improve version tag handling; add packaging step for CurseForge

## v4-23 (2026-01-23)

- Improve version determination logic in release workflow with clearer error messaging

## v4-22 (2026-01-23)

- Refactor release workflow to improve version determination logic and condition checks

## v4-21 (2026-01-23)

- Refactor Config module for improved readability and consistency in function formatting

## v4-5 (2026-01-23)

- Add Auto Rep Switch and Copy Item IDs features to README [major]

---

## Historical notes (pre-automation)

These hand-written entries predate the automated changelog and use the old version scheme.

### [2.5.1] - 2026-01-20

#### Fixed (Midnight 12.0 compatibility audit)

- **WowheadLink**: Fixed `C_Spell.GetSpellInfo` usage — the API returns a table in Midnight (the deprecated global `GetSpellInfo` is removed); now correctly extracts `.name` from the result table.
- **AutoRepSwitch**: Added `issecretvalue` guard on `CHAT_MSG_COMBAT_FACTION_CHANGE` messages — in Midnight, chat messages received inside instances are Secret Values; comparing them would cause Lua errors. When the message is secret the module now falls back to the snapshot-comparison path. Also registered the new `FACTION_STANDING_CHANGED` event (added in Midnight 12.0.0) as an additional trigger alongside `UPDATE_FACTION` for more reliable reputation change detection.

### [1.5.0] - 2026-01-01

#### Added

- **Auto Rep Switch Module**: Automatically switches the watched reputation to the faction you just gained reputation with.

### [1.4.1] - 2025-09-29

#### Changed

- **Major Rebranding**: Addon renamed from ColdSnap to B.O.L.T (Brittle and Occasionally Lethal Tweaks)
- **Updated Commands**: New slash commands `/bolt` and `/b` (replaces `/coldsnap` and `/cs`)
- **Updated Database**: SavedVariables now use BOLTDB instead of ColdSnapDB

### [1.4.0] - 2025-09-16

#### Changed

- **Skyriding Module**: Major behavior change - overrides now only activate while holding left mouse button
- **Safer Operation**: No more permanent key binding changes that could get stuck
- **User Control**: Full control over when enhanced controls are active

#### Fixed

- Resolved held-down key issues in skyriding mode
- Improved safety when exiting skyriding or entering combat
- Better handling of key state conflicts

### [1.0.7] - 2025-08-30

#### Added

- **Playground Module**: New module for fun features with limited practical use
- **Auto Confirm Exit**: Automatically skip the "Are you sure you want to exit game?" confirmation popup

#### Changed

- Moved favorite toy feature from Game Menu module to new Playground module
- Reorganized configuration UI with separate sections for Game Menu and Playground modules

### [1.0.0] - 2025-08-26

#### Added

- Leave Group/Raid/Delve button in ESC menu
- Reload UI button in ESC menu top-right corner
- Configuration UI accessible via `/cs` command
- Integration with WoW's Interface > AddOns settings
- Module-based architecture for easy expansion
- Smart group detection (parties, raids, delves, scenarios)
- Leadership transfer before leaving groups
