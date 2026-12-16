import Foundation

/// Packs bundle named sounds and select a default sound for each event.
final class SoundPack: Identifiable, Sendable {
    let id: String
    let name: String
    let directory: URL

    private let soundLabels: [String: String]
    var sounds: [String] { soundLabels.keys.sorted() }
    let eventSounds: [NotificationEvent: String]

    private let fallback: SoundPack?

    init(id: String, name: String, directory: URL, soundLabels: [String: String], eventSounds: [NotificationEvent: String], fallback: SoundPack? = nil) {
        let sounds = soundLabels.keys
        precondition(!sounds.isEmpty && soundLabels.values.allSatisfy { !$0.isEmpty }, "Each sound needs a display name")
        precondition(sounds.allSatisfy { $0.range(of: "^[A-Za-z0-9_-]+\\.wav$", options: .regularExpression) != nil },
                     "Sounds must use filename-safe WAV names")
        precondition(NotificationEvent.allCases.allSatisfy { eventSounds[$0].map(sounds.contains) ?? (fallback != nil) },
                     "Every event must select a sound in the pack")
        self.id = id
        self.name = name
        self.directory = directory
        self.soundLabels = soundLabels
        self.fallback = fallback
        self.eventSounds = eventSounds
    }

    func cueLabel(for event: NotificationEvent) -> String {
        if let filename = eventSounds[event] { return soundLabels[filename]! }
        return fallback!.cueLabel(for: event)
    }

    func fileURL(for event: NotificationEvent) -> URL {
        if let filename = eventSounds[event] { return directory.appendingPathComponent(filename) }
        return fallback!.fileURL(for: event)
    }

    // macOS notification sounds use unique filenames at the bundle resource root.
    func notificationSoundName(for event: NotificationEvent) -> String {
        if let filename = eventSounds[event] { return "\(id)-\(filename)" }
        return fallback!.notificationSoundName(for: event)
    }
}

struct SoundPackRegistry {
    let packs: [SoundPack]
    let defaultPack: SoundPack

    init(packs: [SoundPack], defaultID: String) {
        precondition(!packs.isEmpty && Set(packs.map(\.id)).count == packs.count, "Sound pack IDs must be unique")
        precondition(packs.allSatisfy { $0.id.range(of: "^[a-z0-9-]+$", options: .regularExpression) != nil }, "Sound pack IDs must be filename-safe")
        guard let defaultPack = packs.first(where: { $0.id == defaultID }) else {
            preconditionFailure("The default sound pack must be registered")
        }
        self.packs = packs
        self.defaultPack = defaultPack
    }

    func pack(id: String?) -> SoundPack {
        packs.first { $0.id == id } ?? defaultPack
    }

    static let bundled: SoundPackRegistry = {
        let peon = SoundPack(id: "peon", name: "Peon", directory: Bundle.main.bundleURL
            .appendingPathComponent("Contents/Resources/SoundPacks/peon", isDirectory: true),
                  soundLabels: ["WorkWork.wav": "“Work Work!”", "JobsDone.wav": "“Job’s done!”",
                          "SomethingNeedDoing.wav": "“Something need doing?”", "Hmmm.wav": "“Hmmm?”",
                          "OkieDokie.wav": "“Okie dokie”", "NotThatKindOfOrc.wav": "“Me not that kind of orc!”",
                          "ReadyToWork.wav": "“Ready to work!”", "WhatYouWant.wav": "“What you want?”",
                          "GetEm.wav": "“Get ’em!”"],
                  eventSounds: [.opened: "WorkWork.wav", .merged: "JobsDone.wav",
                                .committed: "Hmmm.wav", .issueOpened: "SomethingNeedDoing.wav", .commented: "GetEm.wav", .mergeReady: "OkieDokie.wav",
                                .ciFailed: "NotThatKindOfOrc.wav", .changesRequested: "WhatYouWant.wav", .reviewRequested: "ReadyToWork.wav"])
        let stronghold = SoundPack(id: "stronghold", name: "Stronghold", directory: Bundle.main.bundleURL
            .appendingPathComponent("Contents/Resources/SoundPacks/stronghold", isDirectory: true),
            soundLabels: ["GreatestLord.wav": "“You are the greatest lord”", "FeelThePower.wav": "“Feel the power”",
                          "Excellent.wav": "“Excellent”", "ItsARout.wav": "“It’s a rout”",
                          "ConstructingSiegeEquipment.wav": "“Constructing siege equipment”", "OnceMoreUntoTheBreach.wav": "“Once more unto the breach”",
                          "GreetingsSire.wav": "“Greetings, sire”", "BuildingsAreOnFire.wav": "“Buildings are on fire”",
                          "WoodNeeded.wav": "“Wood needed”"],
            eventSounds: [.opened: "GreetingsSire.wav", .changesRequested: "WoodNeeded.wav",
                          .ciFailed: "BuildingsAreOnFire.wav", .merged: "GreatestLord.wav",
                          .mergeReady: "Excellent.wav", .committed: "ItsARout.wav",
                          .commented: "ConstructingSiegeEquipment.wav", .issueOpened: "OnceMoreUntoTheBreach.wav",
                          .reviewRequested: "FeelThePower.wav"])
        let osrs = SoundPack(id: "osrs", name: "OSRS", directory: Bundle.main.bundleURL
            .appendingPathComponent("Contents/Resources/SoundPacks/osrs", isDirectory: true),
            soundLabels: ["Teleport.wav": "Teleport", "SlayerBell.wav": "Slayer bell",
                          "HighAlchemy.wav": "High Level Alchemy", "WhipSpecial.wav": "Abyssal whip special",
                          "BlockTeleport.wav": "Teleport blocked", "YouAreDead.wav": "“You Are Dead!”",
                          "UniqueDrop.wav": "Unique drop", "QuestComplete.wav": "Quest Complete",
                          "TownCrierBell.wav": "Town Crier bell"],
            eventSounds: [.opened: "Teleport.wav", .reviewRequested: "SlayerBell.wav",
                          .committed: "HighAlchemy.wav", .commented: "WhipSpecial.wav",
                          .changesRequested: "BlockTeleport.wav", .ciFailed: "YouAreDead.wav",
                          .mergeReady: "UniqueDrop.wav", .merged: "QuestComplete.wav",
                          .issueOpened: "TownCrierBell.wav"])
        let xqc = SoundPack(id: "xqc", name: "XQC", directory: Bundle.main.bundleURL
            .appendingPathComponent("Contents/Resources/SoundPacks/xqc", isDirectory: true),
            soundLabels: ["JustSwarmIt.wav": "“Just swarm it”", "ThatsYourJob.wav": "“That’s your job”",
                          "KeepSwarming.wav": "“Keep swarming it”", "StillYapping.wav": "“You’re still yapping”",
                          "BetterBeFixed.wav": "“This better be fixed”", "FireYourself.wav": "“Fire yourself”",
                          "JustSendIt.wav": "“Whatever, just send it”", "ItWorks.wav": "“Okay, it works. Let’s go!”",
                          "WeHaveAProblem.wav": "“We have a problem!”", "GarbageEnjoyer.wav": "“I’m a garbage enjoyer”"],
            eventSounds: [.opened: "JustSwarmIt.wav", .reviewRequested: "ThatsYourJob.wav",
                          .committed: "KeepSwarming.wav", .commented: "StillYapping.wav",
                          .changesRequested: "BetterBeFixed.wav", .ciFailed: "FireYourself.wav",
                          .mergeReady: "JustSendIt.wav", .merged: "ItWorks.wav",
                          .issueOpened: "WeHaveAProblem.wav"])
        let xqcExplicit = SoundPack(id: "xqc-explicit", name: "XQC Explicit", directory: Bundle.main.bundleURL
            .appendingPathComponent("Contents/Resources/SoundPacks/xqc-explicit", isDirectory: true),
            soundLabels: ["CodeThing.wav": "“Fucking do the code thing!”", "ExecuteCode.wav": "“Execute the code!”",
                          "MeltTokens.wav": "“Fucking melt tokens!”", "SlopPrompts.wav": "“Slop prompts!”",
                          "DontDoThat.wav": "“Don’t do that shit”", "BlewUp.wav": "“My shit blew up”",
                          "SendIt.wav": "“Fuck it, send it!”", "Moon.wav": "“Fuck it, send it to the moon!”",
                          "ThisShit.wav": "“Fuck this shit!”", "SomeBullshit.wav": "“Some bullshit”",
                          "NoFuckThat.wav": "“No, fuck that”", "Hard.wav": "“That shit’s hard, pal”",
                          "NoShit.wav": "“No shit, it’s easy”", "DontGive.wav": "“I don’t give a shit”"],
            eventSounds: [.opened: "CodeThing.wav", .reviewRequested: "ExecuteCode.wav",
                          .committed: "MeltTokens.wav", .commented: "SlopPrompts.wav",
                          .changesRequested: "DontDoThat.wav", .issueOpened: "BlewUp.wav",
                          .mergeReady: "SendIt.wav", .merged: "Moon.wav"],
            fallback: xqc)
        return SoundPackRegistry(packs: [peon, stronghold, osrs, xqc, xqcExplicit], defaultID: peon.id)
    }()
}
