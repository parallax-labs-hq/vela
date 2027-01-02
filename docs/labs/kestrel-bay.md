# Kestrel Bay: the world of the labs

> **Approved by parallax 2026-12-16.** The labs move to these names next. Everything here is made up: the city, companies, schools, people and attackers.

Every lab happens in one made-up harbor city, **Kestrel Bay**. AP Networking students are the junior crew at **Tidewire Technical Services**, a local IT shop, and they follow one client, the **Glitch & Grind** gaming café, from a single cramped office to a second café and the city's **Harbor Cup** esports final. AP Cybersecurity students are interns in the SOC at **Seawall Security**, the firm other companies call when someone attacks them. Its biggest client is **Left Coast Boardshop**, the city's online skate and snowboard company. The same ISP (**Kestrel Fiber**), payment processor (**Clamshell Pay**), news site (**The Daily Gull**), smart bulb brand (**Glowly**), schools and attackers turn up in both courses, so a student who takes both sees the same city from two sides.

> **Changed 2026-12-28 (parallax):** Left Coast Boardshop replaces the photo app Snapgram everywhere. Some older pages and links outside the labs may still say Snapgram.

> **Changed 2027-01-02 (parallax):** AP Cybersecurity students now work at **Seawall Security**, and Left Coast Boardshop is its client. Foundry Tech High is now **Kestrel Bay High**.

## What the labs use today

| Name | What it is now | Where |
|---|---|---|
| Left Coast Boardshop | Online skate and snowboard company, the AP Cybersecurity default client (chosen 2026-12-28) | AP SEC Campaigns 1 to 6, 10, 12, 13, 16 |
| WorstBuy | Electronics store chain, the brick-and-mortar company (chosen 2026-12-08) | AP SEC Campaign 1, ethics cases, scenario plans |
| Parallax Supply Co. | Small online store | AP Networking Campaigns 3, 9, 10, 12; AP SEC Campaigns 14, 15 |
| Left Coast Labs | Board design company Left Coast Boardshop buys | AP SEC Campaign 4 |
| Harbor Point Clinic | Clinic with a patient portal | AP SEC Campaigns 5, 7 |
| Deep Lantern | Submarine with three networks | AP SEC Campaign 7 |
| Eastside emergency shelter | Shelter with slow satellite Wi-Fi | AP SEC Campaign 6 |
| Ticket Desk | Outdated web app with an advisory | AP SEC Campaign 9 |
| (unnamed) "a small office", "a community makerspace", "Game Day" venue | The AP Networking client all year | AP Networking Campaigns 2, 4 to 9, 11, 12 |

Two problems: AP Networking has no named client at all, and Parallax Supply Co. borrows our real brand, so students can't tell the pretend company from the real one.

## The city

**Kestrel Bay** (pick one: Kestrel Bay, Port Ember or Lumen Harbor). A harbor city of about 400,000. The old shipyards became **the Foundry**, a tech district where Left Coast Boardshop has its headquarters. Landmarks the labs can name: Pier 9 Arena, Gullwing Mall, the Old Ferry Terminal, the Kestrel Bay Naval Yard and the Eastside neighborhood.

## Who the students are

| Course | Students are | Why |
|---|---|---|
| AP Networking | The junior crew at **Tidewire Technical Services**, a managed IT shop that fixes and builds networks for clients | Every AP NET campaign is client work: help desk, rescue, upgrade, build-out |
| AP Cybersecurity | Interns in the SOC at **Seawall Security**, a firm that protects other companies | Every AP SEC campaign is client work too: each new client brings a new kind of problem |

## The main companies

| Name | What it is | Domain | Course |
|---|---|---|---|
| **Left Coast Boardshop** (new 2026-12-28) | Online skate and snowboard shop with a paid membership, **Early Tide** (first pick of new boards, free shipping); HQ and warehouse in the Foundry; mascot **Switch**, a raccoon | leftcoastboardshop.example | AP SEC main client |
| **WorstBuy** (keep) | Electronics store chain, flagship at Gullwing Mall, web store with order pickup and a loyalty program, **WorstBuy Perks** | worstbuy.example | AP SEC store cases |
| **Glitch & Grind** (new) | Gaming café and coffee bar with a merch web store, **the G&G Shop**; tiny office upstairs; opens a second café, **Glitch & Grind Eastside** | glitchandgrind.example | AP Networking client all year |
| **The Tinker Yard** (new) | Community makerspace moving into the Old Ferry Terminal | tinkeryard.example | AP NET Campaign 7 |
| **Tidewire Technical Services** (new) | The IT shop the AP NET students work for, run by founder **Nadia Ferro** | tidewire.example | AP Networking |
| **Seawall Security** (new 2027-01-02) | The security firm the AP SEC students work for. It watches its clients' networks and answers when one is attacked. **Marisol Tran** runs its SOC | seawallsecurity.example | AP Cybersecurity |

Other options for the AP NET client: **Bao Down** (dumpling food-truck fleet with online ordering) or **Sole Patrol** (sneaker resale shop). Glitch & Grind is the recommendation because guests on café Wi-Fi, smart lights, consoles and the Harbor Cup fit Campaigns 6 and 9 with no stretching.

Style guides (drafts) show how each company looks and talks: [Left Coast Boardshop](https://parallax-labs.org/brands/left-coast-boardshop/), [WorstBuy](https://parallax-labs.org/brands/worstbuy/) and [Glitch & Grind](https://parallax-labs.org/brands/glitch-and-grind/). Each company keeps its own colors in its store, apps and gear. When Parallax Labs sites or branding show a company, its art is drawn in the **Arcade Carpet** colors: background `#1B0F3B`, main `#FF5FA2`, accent `#3DE8E0` (parallax, 2026-12-26).

### What Left Coast Boardshop has to protect

The shop keeps as little about its customers as it can: a name, an email, a shipping address, past orders and a password (stored hashed). **Clamshell Pay** handles the cards, so card numbers never reach the shop. It doesn't track, profile or sell anything about its riders. That still leaves plenty worth stealing: customer accounts, Early Tide memberships, staff payroll, the web store itself, and the board designs at Left Coast Labs. A good question for any lab: what could the shop stop keeping?

## The practice store on the range

The practice store on ep-10 is OWASP Juice Shop dressed as one of three Kestrel Bay stores, picked when ep-10 is set up: **the G&G Shop** for AP Networking (vela-setup --store gg), **WorstBuy's web store** for AP Cybersecurity (vela-setup --store worstbuy) or **Left Coast Boardshop** (vela-setup --store leftcoast; draft, no lab needs it yet). Lab DNS answers shop.glitchandgrind.example, store.worstbuy.example and leftcoastboardshop.example for it.

## The people at the companies

**Nadia Ferro**, founder of Tidewire (hands the AP NET crew its tickets); **Rosa Vance**, owner of Glitch & Grind (the AP NET client who calls the help desk); **Marisol Tran**, head of Seawall Security's SOC (hands the AP SEC interns their work); **Priya Hale**, Left Coast Boardshop's security chief (the client who calls Seawall first); **Gus Moreno**, manager of WorstBuy's Gullwing Mall store (the laptop left on the bus in AP SEC Campaign 12). Campaign 12's five made-up staff accounts stay as they are: Ana Ruiz, Ben Okafor, Cleo Park, Dev Shah and Eli Moss.

## The supporting cast

| Name | What it is | Shows up in |
|---|---|---|
| **Kestrel Fiber** | The city's ISP; the "Internet" side of every lab | AP NET Campaigns 4, 11, 12; AP SEC Campaign 6 |
| **Clamshell Pay** | Card payment processor used by Left Coast Boardshop, WorstBuy and Glitch & Grind | AP SEC Campaigns 14, 15; AP NET Campaign 8 (payment terminals get their own zone) |
| **Glowly** | Cheap smart bulbs and cameras with default passwords | AP NET Campaign 6; AP SEC Campaign 8 |
| **Patchwork Software** | Makes Ticket Desk, the outdated app | AP SEC Campaign 9 |
| **Nimbus Nest** | Cloud host the city's web stores run on, Left Coast Boardshop's included | AP SEC Campaigns 12, 13 |
| **The Daily Gull** | Local news site: headlines, phishing lures, breach stories | Briefings and Debriefs in both courses; AP SEC Campaigns 2, 15 |
| **Harbor Point Clinic** (keep) | Clinic by the harbor with a patient portal, **TideChart** | AP SEC Campaigns 5, 7 |
| **Eastside Community Shelter** (keep, tidied name) | Shelter with slow satellite Wi-Fi | AP SEC Campaign 6 |
| **Deep Lantern** (keep) | Submarine based at the Kestrel Bay Naval Yard | AP SEC Campaign 7 |
| **Prairie Line Equipment** (keep) | Farm-equipment maker inland that ships through the Port of Kestrel Bay; its connected tractor controller is the IoT case | AP SEC Campaigns 8, 11 |
| **Left Coast Labs** | Board design workshop Left Coast Boardshop bought; it used to be **Brightloom Research** | AP SEC Campaign 4 |

## The attackers (the three attacks in AP SEC Campaign 1)

| Name | Type | What they want | Target |
|---|---|---|---|
| **Null Society** | Organized crime that talks like a movement | Money: card skimming and stolen logins for sale, wrapped in slogans about a cause | Clamshell Pay merchants (Left Coast Boardshop, WorstBuy, Glitch & Grind) |
| **Static Gulls** | Hacktivists | Attention: defacing and leaking after Left Coast Boardshop starts selling its limited boards to paying Early Tide members first | Left Coast Boardshop |
| **Copperhand** | Insider or competitor espionage | Left Coast Boardshop's secret board designs, above all the **Crossover** prototype: one board that takes wheels in summer and bindings in winter | Left Coast Labs |

**Null Society** *(new 2026-12-28; it was Velvet Raccoon)* is a force in Kestrel Bay: organized, recruiting, and always ready with a statement. Its first line is "You are nothing to them." It says it fights companies that collect too much data about people. Then it sells the data it steals. Students weigh what the group says against what it takes. *(Story approved by parallax 2026-12-31.)* Always write the full name.

**The Open Door** *(new 2026-12-28, draft)* is Null Society's dare to the whole city: [a game of 32 locks](https://the-open-door.parallax-labs.org) on the old computer from the Old Ferry Terminal. Notes left all over that computer are the player's only help. The Kestrel Bay Harbor Office gave permission for people to play, so breaking in is allowed there and nowhere else. The [student page](apcyb/the-open-door.md) has the class version.

**Platform Zero** *(new 2026-12-29, draft)* is the place behind The Open Door, where Null Society says it meets and trains. Its first set is **Green Friday**: at seven o'clock on the busiest shopping night of the year, every screen at WorstBuy turned green. Players work out how from thirteen pieces of evidence. It started with an email to **Dale Pruitt**, a tired assistant manager. Students play it [at home](https://platform-zero.parallax-labs.org) or in the lab's CTFd.

They come back later in the year: Campaign 2's phishing is Null Society, Campaign 4's missing Crossover prototype is Copperhand, and Campaign 16's red cell plays one of them.

## Schools and teachers (the whole pathway)

Kestrel Bay Unified School District runs the city's schools, so every course from elementary to high school can visit the same people. Students meet a teacher in one grade and see them again later as a mentor, a client or a Harbor Cup coach.

| School | Grades | Teacher or staff | Role in the labs |
|---|---|---|---|
| **Tidepool Elementary** | TK to 5 | **Ms. June Abara**, 3rd grade, runs the **Tidepool Tinkerbots** robotics club | Younger-grade stories (edge level 0): the Tinkerbots, the class tablet that won't connect, a kind first look at passwords |
| **Gullwing Middle School** | 6 to 8 | **Mr. Felix Olmedo**, computer science and adviser to the **Gullwing Gulls** esports club | Middle-school stories (edge level 1); AP CSP projects; the Gulls play the junior bracket at the Harbor Cup |
| **Kestrel Bay High** (was Foundry Tech High until 2027-01-02) | 9 to 12, CTE magnet | **Dr. Imani Brooks**, networking; **Mr. Theo Lindgren**, cybersecurity and the **Flag Foundry** capture-the-flag team; **Coach Dee Ramos**, the **Foundry Forge** esports team | Places students on Tidewire and Seawall Security internships; Dr. Brooks opens AP NET Campaign 1, Mr. Lindgren opens AP SEC Campaign 1 |
| **Drydock High** | 9 to 12 | **Coach Marcus Bell**, the **Eastside Riptide** esports team | Kestrel Bay High's friendly rival in the Harbor Cup final |
| **District office** | all | **Walt Fenner**, district network director | The in-story voice of the rule that nobody touches the district network without written permission; signs off on the Harbor Cup network |

### The regulars: customers who keep coming back

Two Kestrel Bay High teachers are also Kestrel Bay's most loyal customers: regulars at Glitch & Grind, Tidewire's most frequent callers, WorstBuy Perks members and Left Coast Boardshop customers. In lab after lab one of them walks in with a new problem. Light satire that stays clean: one makes every mistake, the other overdoes every fix.

| Regular | What they keep bringing in | What students learn from them |
|---|---|---|
| **Mr. Gary Pendergast**, history, scared of technology | Prints every email and files it. Password is on a sticky note under the keyboard ("it's hidden"). Thinks "the cloud" is a weather problem. Clicks every "You won a gift card!" link, then unplugs the monitor to stop the virus. Reports the Internet is down when his laptop is in airplane mode. | Help desk tickets, the phishing victim, the sticky-note ethics case, why user training matters. Students fix his problems kindly: the joke is his habits, never his age. |
| **Ms. Zara Quill**, engineering, extremely into technology | Her smart coffee mug has its own VLAN. Labels cables with a label maker, then labels the label maker. Answers "how are you?" with her uptime. Once segmented the staff lounge microwave "for its own good". | The over-engineered answer students must right-size, the policy too strict for real people to follow, when security gets in the way of the job. |

The two are friends. Pendergast asks Quill for help, Quill's fix is ten times bigger than needed, and the students find the version in between.

### Lab openers: the regular's problem is the lab's problem

Each campaign's Briefing opens with a one-line in-world hook, usually a regular calling or walking in, and the problem they bring is always the exact fault the students will find.

| Campaign | Opener |
|---|---|
| AP NET 2 Help desk | "Oh no. Mr. Pendergast broke his computer again." (His Wi-Fi switch is off, and his printer is on the guest network.) |
| AP NET 4 Small office rescue | Rosa Vance, owner of Glitch & Grind: "The Internet is down!" Mr. Pendergast, drinking coffee there: "Mine too, I think it's the weather." (A wrong gateway, not the Internet.) |
| AP NET 5 Office upgrade | Ms. Quill sends a 40-page Wi-Fi plan for a 12-table café. Your job: the 1-page version that works. |
| AP NET 6 Guard the office | Someone set the Glowly smart lights to "admin / admin". Mr. Pendergast swears it wasn't him. It was him. |
| AP NET 8 Segment the office | Ms. Quill wants nine VLANs. The café needs four. Find the four. |
| AP NET 9 Game Day | The Harbor Cup final, Kestrel Bay High vs. Drydock High at Pier 9 Arena, 2,000 phones on the Wi-Fi, and Coach Ramos just plugged a gaming PC into the staff switch. |
| AP SEC 2 Left Coast's bad week | Mr. Pendergast forwards "You won a free board!" to the whole faculty "to be safe". |
| AP SEC 6 Harden the network | Ms. Quill's password policy needs 32 characters, changed daily. Nobody can log in. Write one people will follow. |
| AP SEC 12 Data at rest | Gus Moreno, WorstBuy's Gullwing Mall manager, left his laptop on the bus. Mr. Pendergast found it and wants to return it, but first he reads the files "to find the owner". |

## Who uses what, campaign by campaign

### AP Networking (client: Glitch & Grind, through Tidewire)

| Campaign | Setting |
|---|---|
| 1 Team launch | First week at Tidewire: Dr. Imani Brooks hands out the tech code of conduct; meet the clients, Glitch & Grind and The Tinker Yard |
| 2 Help desk | Rosa's tickets from the café's upstairs office |
| 3 Lock it down | The G&G Shop, Glitch & Grind's merch web store (replaces Parallax Supply Co.) |
| 4 Small office rescue | "The Internet is down" at Glitch & Grind (it isn't; Kestrel Fiber is fine) |
| 5 Office upgrade | The café adds tables and staff: better Wi-Fi |
| 6 Guard the office | Guest Wi-Fi for gamers, Glowly smart lights, a console on the staff network |
| 7 Build the makerspace | The Tinker Yard moves into the Old Ferry Terminal |
| 8 Segment the office | Staff, guests, game PCs and Clamshell Pay terminals each get a zone |
| 9 Game Day (capstone) | Glitch & Grind runs the network for the Harbor Cup esports final at Pier 9 Arena |
| 10 Read the wire | Register a made-up customer on the G&G Shop and read it on the wire |
| 11 Branch office | Glitch & Grind Eastside opens, linked to the first café over Kestrel Fiber |
| 12 Store downtime SOC | The G&G Shop goes down during the limited Harbor Cup jersey drop |
| 13 Network jobs and AI | Jobs at Tidewire, Left Coast Boardshop, Kestrel Fiber and WorstBuy |

### AP Cybersecurity (Seawall Security's SOC)

| Campaign | Client and setting |
|---|---|
| 1 Open the SOC | Seawall Security opens its SOC; Mr. Theo Lindgren places the interns; Priya Hale of Left Coast Boardshop is the first client; profile Null Society, Static Gulls, Copperhand |
| 2 Left Coast's bad week | Null Society phishing Left Coast Boardshop staff |
| 3 Kill chain and risk | Left Coast Boardshop |
| 4 Secure the building | Left Coast Labs (formerly Brightloom Research); Copperhand |
| 5 Attacks on the wire | Left Coast Boardshop's Foundry HQ office network; Harbor Point Clinic's TideChart portal |
| 6 Harden the network | Left Coast Boardshop policies; Eastside Community Shelter Wi-Fi |
| 7 Segment and detect | Two clients: Deep Lantern and Harbor Point Clinic |
| 8 Know your devices | Left Coast Boardshop's device inventory, Glowly cameras included |
| 9 Patch and harden | Patchwork Software's Ticket Desk |
| 10 Prove who you are | Left Coast Boardshop accounts |
| 11 Watch the endpoints | WorstBuy's 20 checkout computers |
| 12 Data at rest | Gus Moreno's lost WorstBuy laptop; Kestrel Bay High's grade share |
| 13 Trust on the wire | Left Coast Boardshop on Nimbus Nest; WorstBuy's web store moves to HTTPS |
| 14 Secure the store | WorstBuy's web store before the holiday rush (replaces Parallax Supply Co.) |
| 15 Catch and respond | WorstBuy and Clamshell Pay; The Daily Gull runs the story |
| 16 Red vs Blue | Seawall defends Left Coast Boardshop against one of the three groups |

## Picks (parallax, 2026-12-16)

1. City: **Kestrel Bay** (decided).
2. AP NET client: **Glitch & Grind** (decided).
3. AP NET students work for **Tidewire Technical Services** (decided).
4. AP SEC Campaigns 14 and 15 use **WorstBuy's web store** (decided).
5. Keep every name and the humor; Mr. Pendergast and Ms. Quill become **recurring customers** rather than running jokes (decided).
6. **Keep WorstBuy** (decided).
7. **Left Coast Boardshop** replaces Snapgram (decided 2026-12-28).
8. **Null Society** replaces Velvet Raccoon as the criminal group (decided 2026-12-28).
9. AP Cybersecurity students work for **Seawall Security**; Left Coast Boardshop becomes a client (decided 2027-01-02).
10. Foundry Tech High becomes **Kestrel Bay High**; its teachers and the rivalry with Drydock High stay (decided 2027-01-02).

## Next

Read the first [name and logo check](kestrel-bay-name-check.md) (draft, not a legal search). Then mark the names approved in names-to-confirm, update the AP Cybersecurity lab-company page, and rewrite the labs course by course. Real school, mascot and district names stay out of every repo.
