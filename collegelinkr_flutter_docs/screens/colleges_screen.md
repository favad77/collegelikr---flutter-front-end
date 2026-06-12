# Screen: Colleges (`/home/colleges`)

Bottom nav tab 2. Browse all active colleges and their courses.

---

## Layout Structure

```
┌────────────────────────────────┐
│  Colleges (124)                │  ← Title + total count
│  [🔍 Search colleges...     ]  │
│                    [Sort ↕]    │
├────────────────────────────────┤
│  ┌──────────────────────────┐  │
│  │ [Logo] GEC Bangalore     │  │  ← College card
│  │        Bengaluru, KA     │  │
│  │        Up to ₹25k comm.  │  │
│  │                      [∨] │  │  ← Expand toggle
│  └──────────────────────────┘  │
│                                │
│  ┌──────────────────────────┐  │
│  │ [Logo] ABC College       │  │
│  │        [Expanded]        │  │
│  │ ┌──────────────────────┐ │  │
│  │ │ Course  Fee  Comm  Date CTA │  ← Fixed header
│  │ │ ─────────────────────│ │  │
│  │ │ B.Tech  50k  ₹8k  31/Dec  [Generate] │
│  │ │ MBA     80k  ₹12k 28/Feb  [📋][📤]   │
│  │ │ BCA     30k  ₹5k  15/Mar  Closed     │
│  │ └──────────────────────┘ │  │
│  └──────────────────────────┘  │
└────────────────────────────────┘
```

## Sort Options (Bottom Sheet)
- Commission: High to Low (default)
- Commission: Low to High

## Search Behaviour
- Searches: College Name + Course Name + Location simultaneously
- Matching courses float to top of expanded table
- Non-matching colleges hidden while search is active
- "No colleges found" empty state

## Application Link CTAs
- `Generate` → generates link + auto-copies → replaced by Copy + Share icons
- `Copy` → copies to clipboard
- `Share` → `share_plus` native share sheet
- `Closed` → label only, no action (closing date passed)
