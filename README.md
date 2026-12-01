# Moo

Which side next? A small, free, open-source breastfeeding side tracker for iPhone, built Lock Screen first.

Tap Left or Right on the Lock Screen when a feed starts. Moo shows which side is next and how long it has been. No account, no ads, no data leaves the phone.

- Plan and architecture: [PLAN.md](PLAN.md)
- Design rules: [DESIGN.md](DESIGN.md), mood board in [design/](design/)

## Build

Requires Xcode 27 and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
make project   # generate Moo.xcodeproj from project.yml
make sim       # build and run in the simulator
```

## License

MIT
