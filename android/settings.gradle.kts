pluginManagement {
    repositories {
        google {
            content {
                includeGroupByRegex("com\\.android.*")
                includeGroupByRegex("com\\.google.*")
                includeGroupByRegex("androidx.*")
            }
        }
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "CalmPlay"

include(":app")
include(":core:designsystem")
include(":core:minigamekit")

// Isolated plug-and-play mini-game modules (1 entry per game).
// Register new games here and in app/src/main/java/com/srini/calmplay/registry/GameRegistry.kt.
include(":games:quiet-farm")
include(":games:forest-friends")
include(":games:meadow-animal-sorter")
include(":games:balance-scale-bridge")
include(":games:caterpillar-pattern-train")
include(":games:berry-basket-ten-frame")
