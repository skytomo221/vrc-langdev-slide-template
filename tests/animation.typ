#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(config-info(title: [Animation]))
== Native animation
A
#pause
B
#meanwhile
#only(1)[ONLY FIRST]
#uncover(2)[UNCOVER SECOND]

== Standard animate API
#animate(effects: ((effect: (self: none, body) => text(weight: "bold", body), subslides: "2-"),))[Animated text]
#pause
Final frame
