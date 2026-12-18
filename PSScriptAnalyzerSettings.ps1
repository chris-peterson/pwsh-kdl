@{
    # PSScriptAnalyzer settings for pwsh-kdl
    # https://learn.microsoft.com/en-us/powershell/utility-modules/psscriptanalyzer/rules/readme

    ExcludeRules = @(
        # Build and docs scripts report progress to the person running them.
        'PSAvoidUsingWriteHost'

        # Cmdlet help lives in docs/Kdl/*.md and ships as exported XML.
        # Comment-based help in src/ would take precedence over that XML in Get-Help.
        'PSProvideCommentHelp'

        # Suggests putting $null on the left side of comparisons to avoid array coercion issues.
        # While technically valid, the right-side style ($var -eq $null) is more readable.
        'PSPossibleIncorrectComparisonWithNull'
    )
}
