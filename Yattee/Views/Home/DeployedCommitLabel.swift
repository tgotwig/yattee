//
//  DeployedCommitLabel.swift
//  Yattee
//
//  Shows which git commit the installed app was deployed from.
//

import SwiftUI

/// The short commit hash that `task build` and `task deploy` build into the app.
/// Shows nothing in other builds, for example from Xcode.
struct DeployedCommitLabel: View {
    private var commit: String {
        Bundle.main.object(forInfoDictionaryKey: "YatteeGitCommit") as? String ?? ""
    }

    var body: some View {
        if !commit.isEmpty {
            Text(verbatim: commit)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
                .allowsHitTesting(false)
        }
    }
}
