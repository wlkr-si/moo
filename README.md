# Moo

[![Part of WLKR.SI](https://wlkr.si/brand/part-of-wlkr-si-light.svg#gh-light-mode-only)](https://wlkr.si)
[![Part of WLKR.SI](https://wlkr.si/brand/part-of-wlkr-si-dark.svg#gh-dark-mode-only)](https://wlkr.si)

Which side next? A small, free, open-source breastfeeding side tracker for iPhone, built Lock Screen first.

Tap Left or Right on the Lock Screen when a feed starts. Moo shows which side is next and how long it has been. No account, no ads, no data leaves the phone. Ask Siri "Moo, which side?" with your hands full. Set feed times in the Dinner bell and it rings like an alarm until you stop it.

- Roadmap: [ROADMAP.md](ROADMAP.md)
- Plan and architecture: [PLAN.md](PLAN.md)
- Design rules: [DESIGN.md](DESIGN.md), mood board in [design/](design/)

## Build

Requires Xcode 27 and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
make project   # generate Moo.xcodeproj from project.yml
make sim       # build and run in the simulator
```

## Website

`site/` is the support and privacy page at [moo.wlkr.si](https://moo.wlkr.si), a static Cloudflare Worker deployed with Wrangler from the WLKR.SI website checkout.

## License

MIT
