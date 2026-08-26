@{
    # This toolkit is a set of interactive console tools, not a module meant
    # for automation pipelines, so a couple of stylistic rules are excluded
    # on purpose rather than worked around:
    #   - PSAvoidUsingWriteHost: every script prints colored, human-facing
    #     status lines (banners, [OK]/[FAIL] rows); Write-Output would break
    #     that and gains nothing since nothing consumes the pipeline output.
    #   - PSUseShouldProcessForStateChangingFunctions: -DryRun already gives
    #     apply-all.ps1 and setup-terminal.ps1 an inspectable no-op mode,
    #     which is the property ShouldProcess exists to provide.
    ExcludeRules = @(
        'PSAvoidUsingWriteHost',
        'PSUseShouldProcessForStateChangingFunctions'
    )

    Rules = @{
        PSAvoidUsingCmdletAliases = @{ Enable = $true }
        PSAvoidUsingPositionalParameters = @{ Enable = $true }
        PSUseDeclaredVarsMoreThanAssignments = @{ Enable = $true }
        PSUseConsistentWhitespace = @{
            Enable = $true
            CheckOpenBrace = $true
            CheckInnerBrace = $true
            CheckOpenParen = $true
        }
    }
}
