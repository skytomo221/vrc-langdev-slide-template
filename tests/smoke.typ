#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(config-info(title: [Smoke 日本語], author: [Tester],
  institution: [Test Lab], date: datetime(year: 2026, month: 12, day: 20), edition: [第42回]))
#title-slide()
= First section
== One
日本語 / English / `inline`
#pause
Overlay two
#focus-slide[Focus message]
= Second section
== Two
#cols(columns: (1fr, 1fr))[Left][$ x^2 + y^2 = z^2 $]
#slide(composer: (1fr, 1fr))[Explicit left][Explicit right]
