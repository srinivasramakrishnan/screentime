package com.srini.calmplay.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.srini.calmplay.core.designsystem.tokens.CalmThemeTokens
import com.srini.calmplay.core.designsystem.tokens.CalmTypography
import com.srini.calmplay.core.minigamekit.MasterAudioMode
import com.srini.calmplay.core.minigamekit.MiniGameModule
import com.srini.calmplay.services.AppSettingsStore
import com.srini.calmplay.services.AudioSessionCoordinator
import com.srini.calmplay.services.SessionTimerCoordinator
import kotlin.math.ceil

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ParentPanelSheet(
    settings: AppSettingsStore,
    audioCoordinator: AudioSessionCoordinator,
    timerCoordinator: SessionTimerCoordinator,
    registeredModules: List<MiniGameModule>,
    onDismiss: () -> Unit
) {
    val palette = CalmThemeTokens.palette
    val masterMode by settings.masterAudioMode.collectAsStateWithLifecycle()
    val windDownEnabled by timerCoordinator.windDownEnabled.collectAsStateWithLifecycle()
    val timerState by timerCoordinator.state.collectAsStateWithLifecycle()
    val hiddenIds by settings.hiddenGameIds.collectAsStateWithLifecycle()

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        containerColor = palette.surfaceTile
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp, vertical = 12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Parent Settings",
                    style = CalmTypography.parentTitle,
                    color = palette.inkPrimary
                )
                TextButton(onClick = onDismiss) {
                    Text("Done", color = palette.accentSage)
                }
            }

            Text(
                text = "100% offline · Zero network permissions · Zero ads or analytics",
                style = CalmTypography.parentCaption,
                color = palette.inkMuted
            )

            Spacer(modifier = Modifier.height(20.dp))
            HorizontalDivider(color = palette.borderHairline)
            Spacer(modifier = Modifier.height(16.dp))

            // Audio Mode
            Text(
                text = "Sound Mode",
                style = CalmTypography.sectionHeader,
                color = palette.inkPrimary
            )
            Spacer(modifier = Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                MasterAudioMode.entries.forEach { mode ->
                    FilterChip(
                        selected = masterMode == mode,
                        onClick = {
                            settings.setMasterAudioMode(mode)
                            audioCoordinator.updateMasterMode(mode)
                        },
                        label = { Text(mode.displayTitle) }
                    )
                }
            }

            Spacer(modifier = Modifier.height(20.dp))
            HorizontalDivider(color = palette.borderHairline)
            Spacer(modifier = Modifier.height(16.dp))

            // Session Timer
            Text(
                text = "Session Boundary",
                style = CalmTypography.sectionHeader,
                color = palette.inkPrimary
            )
            val remainingMin = timerCoordinator.remainingSeconds()?.let { ceil(it / 60.0).toInt() }
            Text(
                text = when {
                    timerCoordinator.isLockedByTimer -> "Session ended — Animals are resting"
                    remainingMin != null -> "About $remainingMin min remaining ($timerState)"
                    else -> "Off (open-ended calm play)"
                },
                style = CalmTypography.parentBody,
                color = palette.inkSecondary
            )
            Spacer(modifier = Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf(10, 15, 20, 30).forEach { minutes ->
                    OutlinedButton(onClick = { timerCoordinator.start(minutes) }) {
                        Text("${minutes}m")
                    }
                }
            }
            Spacer(modifier = Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = { timerCoordinator.extend(5) }) {
                    Text("+5 min")
                }
                OutlinedButton(onClick = { timerCoordinator.resetAndTurnOff() }) {
                    Text("Reset / Off")
                }
            }
            Spacer(modifier = Modifier.height(8.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Gentle 2-min moon wind-down cue",
                    style = CalmTypography.parentBody,
                    color = palette.inkPrimary
                )
                Switch(
                    checked = windDownEnabled,
                    onCheckedChange = { timerCoordinator.setWindDownEnabled(it) }
                )
            }

            if (registeredModules.isNotEmpty()) {
                Spacer(modifier = Modifier.height(20.dp))
                HorizontalDivider(color = palette.borderHairline)
                Spacer(modifier = Modifier.height(16.dp))

                Text(
                    text = "Games",
                    style = CalmTypography.sectionHeader,
                    color = palette.inkPrimary
                )
                Spacer(modifier = Modifier.height(8.dp))
                settings.orderedModules(registeredModules).forEach { module ->
                    val visible = module.descriptor.id !in hiddenIds
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(vertical = 6.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = module.descriptor.title,
                                style = CalmTypography.parentBody,
                                color = palette.inkPrimary
                            )
                            Text(
                                text = module.descriptor.parentDescription,
                                style = CalmTypography.parentCaption,
                                color = palette.inkSecondary
                            )
                        }
                        Switch(
                            checked = visible,
                            enabled = !visible || settings.canHideGame(module.descriptor.id, registeredModules),
                            onCheckedChange = {
                                settings.setGameVisibility(module.descriptor.id, it, registeredModules)
                            }
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(24.dp))
        }
    }
}
