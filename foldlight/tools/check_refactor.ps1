param(
    [string]$GodotPath = 'godot',
    [switch]$All,
    [string[]]$SelectedTests = @(),
    [int]$TimeoutSeconds = 300
)

$ErrorActionPreference = 'Stop'
$projectPath = Split-Path -Parent $PSScriptRoot
$engine = (Get-Command $GodotPath -ErrorAction Stop).Source
$resultsPath = Join-Path $projectPath 'build/refactor-checks'
[void](New-Item -ItemType Directory -Force -Path $resultsPath)
[void](New-Item -ItemType File -Force -Path (Join-Path $projectPath 'build/.gdignore'))
$oldAppData = $env:APPDATA
$oldLocalAppData = $env:LOCALAPPDATA
$runId = [guid]::NewGuid().ToString('N')

function Invoke-Check([string]$Name, [string[]]$EngineArguments) {
    $runtimePath = Join-Path $resultsPath ('userdata/' + $runId + '/' + $Name)
    $env:APPDATA = Join-Path $runtimePath 'Roaming'
    $env:LOCALAPPDATA = Join-Path $runtimePath 'Local'
    [void](New-Item -ItemType Directory -Force -Path $env:APPDATA, $env:LOCALAPPDATA)
    $stdout = Join-Path $resultsPath ($Name + '.log')
    $stderr = Join-Path $resultsPath ($Name + '.errors.log')
    $arguments = @('--headless', '--path', ('"' + $projectPath + '"')) + $EngineArguments
    $process = Start-Process -FilePath $engine -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $completed = $process.WaitForExit($TimeoutSeconds * 1000)
    if (-not $completed) {
        Stop-Process -Id $process.Id -Force
        $process.WaitForExit()
    }
    $errors = @(Select-String -Path $stdout, $stderr -Pattern 'SCRIPT ERROR|Parse Error|\[FAIL\]|: FAIL|^ERROR:' -ErrorAction SilentlyContinue)
    $passed = $completed -and $process.ExitCode -eq 0 -and $errors.Count -eq 0
    Write-Host ('[{0}] {1}' -f $(if ($passed) { 'PASS' } else { 'FAIL' }), $Name)
    if (-not $passed) { $errors | Select-Object -First 4 | ForEach-Object { Write-Host $_.Line } }
    return [pscustomobject]@{ Name = $Name; Passed = $passed; ExitCode = $process.ExitCode; TimedOut = -not $completed; Log = $stdout }
}

try {
    $results = @()
    $results += Invoke-Check 'import' @('--editor', '--import', '--quit')
    if (-not $results[0].Passed) { throw 'Godot import failed; see build/refactor-checks/import.errors.log.' }
    $testNames = @(
        'test_render_redraw_3_18',
        'test_growth_repairs_3_18',
        'test_miasma_readability_3_18',
        'test_deep_encounters_3_18',
        'test_boss_lockdown_3_18',
        'test_boss_pressure_3_18',
        'test_dash_blast_combat_3_18',
        'test_endless_encounters_3_17',
        'test_endless_balance_3_17',
        'test_endless_boss_hud_3_17',
        'test_endless_escort_visual_3_17',
        'test_boss_roster_3_17',
        'test_boss_spawn_budget_3_17',
        'test_endless_growth_3_16',
        'test_endless_flow_3_16',
        'test_endless_growth_ui_3_16',
        'test_combat_spatial_queries_3_16',
        'test_active_collection_3_15',
        'test_active_collection_flow_3_15',
        'test_active_collection_ui',
        'test_reward_input_guard',
        'test_result_input_guard',
        'test_title_exit_safety',
        'test_pointer_scene_transition',
        'test_ui_lifecycle_stress',
        'test_web_endless_race_bridge',
        'test_native_race_lobby',
        'test_deferred_ui_focus',
        'test_unified_endless_pause',
        'test_unified_presentation',
        'test_unified_mode_settings',
        'test_input_contract_3_0',
        'test_shared_combat_inputs',
        'test_mobile_touch_controls',
        'test_android_safe_area',
        'test_android_back_safety',
        'test_mobile_modal_input',
        'test_mobile_boss_continue',
        'test_mobile_presentation',
        'test_pause_browse_code_3_4_2',
        'test_player_combat_3_0',
        'test_rogue_session_3_0',
        'test_prologue_pause_ui_3_0',
        'test_quick_tutorial_overlay_3_4',
        'test_combat_ui_teaching_3_7',
        'test_endless_title_flow_3_7',
        'test_reward_modal_safety_3_4_3',
        'test_reflection_pathing_3_7',
        'test_return_relay_3_8',
        'test_player_hit_reaction_3_5_1',
        'test_enemy_hit_feedback_3_4_1',
        'test_combat_impact_feedback',
        'test_endless_combat_feedback',
        'test_audio_quality',
        'test_music_context',
        'test_music_playback',
        'test_region_visual_layers_3_3',
        'test_formal_art_feedback_pass_3_6',
        'test_challenge_tutorial_passive',
        'test_full_rogue_route_3_0',
        'test_endless_mission_reward_lanes_3_9',
        'test_endless_2_0_runtime_reuse',
        'test_endless_objective_contract',
        'test_endless_objective_target',
        'test_endless_objective_facilities',
        'test_endless_landmarks',
        'test_endless_return_capture_3_14',
        'test_endless_completion_transition_3_14',
        'test_endless_zone_director',
        'test_endless_zone_exposure',
        'test_endless_map_variants',
        'test_endless_navigation_overlay',
        'test_endless_navigation_integration',
        'test_interactive_route_atlas',
        'test_route_destination_context',
        'test_reward_card_motion',
        'test_tide_beacon_exploration',
        'test_rogue_checkpoint_stages_3_0',
        'test_rogue_pressure_curve',
        'test_boss_fairness_4_0',
        'test_boss_clear_transition',
		'test_boss_paper_puppet',
		'test_boss_puppet_lifecycle',
		'test_shutter_seraph',
		'test_shutter_seraph_placement',
        'test_cinder_mine',
        'test_cinder_mine_placement',
        'test_projectile_visual_budget',
        'test_weapon_volley_accuracy',
        'test_weapon_progression',
        'test_weapon_checkpoint_migration',
        'test_weapon_reward_flow',
        'test_weapon_arsenal_combat',
        'test_weapon_arsenal_ui',
        'test_terrain_context_hint',
        'test_temporary_hazard_pause',
        'test_combat_transient_cleanup',
        'test_game_locale_lock'
    )
    if ($SelectedTests.Count -gt 0) {
        foreach ($selected in $SelectedTests) {
            if ($selected -notmatch '^test_[a-zA-Z0-9_]+$' -or -not (Test-Path -LiteralPath (Join-Path $projectPath ('tests/integration/' + $selected + '.gd')))) {
                throw ('Unknown integration test: ' + $selected)
            }
        }
        $testNames = $SelectedTests
    } elseif ($All) {
        $testNames = @(Get-ChildItem -LiteralPath (Join-Path $projectPath 'tests/integration') -Filter 'test_*.gd' | ForEach-Object { $_.BaseName })
    }
    foreach ($testName in $testNames) {
        $results += Invoke-Check $testName @('--script', ('res://tests/integration/' + $testName + '.gd'))
    }
    $results | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $resultsPath 'results.json') -Encoding utf8
    $failed = @($results | Where-Object { -not $_.Passed })
    Write-Host ('{0}/{1} checks passed. Logs: {2}' -f ($results.Count - $failed.Count), $results.Count, $resultsPath)
    if ($failed.Count -gt 0) { exit 1 }
} finally {
    $env:APPDATA = $oldAppData
    $env:LOCALAPPDATA = $oldLocalAppData
}
