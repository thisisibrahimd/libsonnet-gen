{
  formatters: {
    exclusions: {
      // Transforms each element using the function f.
      mapPaths(f): { formatters+: { exclusions+: { paths: std.map(f, super.paths) } } },
      // Allowed values: `"strict"`, `"lax"`, `"disable"`
      //
      // Default: `"strict"`
      withGenerated(generated): { formatters+: { exclusions+: { generated: generated } } },
      withPaths(paths): { formatters+: { exclusions+: { paths: if std.isArray(v=paths) then paths else [paths] } } },
      // **Note:** This function appends passed data to existing values
      withPathsMixin(paths): { formatters+: { exclusions+: { paths+: if std.isArray(v=paths) then paths else [paths] } } },
      // Default: `false`
      withWarnUnused(warnUnused): { formatters+: { exclusions+: { 'warn-unused': warnUnused } } },
    },
    // Transforms each element using the function f.
    mapEnable(f): { formatters+: { enable: std.map(f, super.enable) } },
    settings: {
      gci: {
        // Transforms each element using the function f.
        mapSections(f): { formatters+: { settings+: { gci+: { sections: std.map(f, super.sections) } } } },
        // Enable custom order of sections.
        //
        // Default: `false`
        withCustomOrder(customOrder): { formatters+: { settings+: { gci+: { 'custom-order': customOrder } } } },
        // Checks that no inline Comments are present.
        //
        // Default: `false`
        withNoInlineComments(noInlineComments): { formatters+: { settings+: { gci+: { 'no-inline-comments': noInlineComments } } } },
        // Drops lexical ordering for custom sections.
        //
        // Default: `false`
        withNoLexOrder(noLexOrder): { formatters+: { settings+: { gci+: { 'no-lex-order': noLexOrder } } } },
        // Checks that no prefix Comments(comment lines above an import) are present.
        //
        // Default: `false`
        withNoPrefixComments(noPrefixComments): { formatters+: { settings+: { gci+: { 'no-prefix-comments': noPrefixComments } } } },
        // Section configuration to compare against.
        //
        // Default: `["standard","default"]`
        withSections(sections): { formatters+: { settings+: { gci+: { sections: if std.isArray(v=sections) then sections else [sections] } } } },
        // Section configuration to compare against.
        //
        // Default: `["standard","default"]`
        //
        // **Note:** This function appends passed data to existing values
        withSectionsMixin(sections): { formatters+: { settings+: { gci+: { sections+: if std.isArray(v=sections) then sections else [sections] } } } },
      },
      gofmt: {
        // Transforms each element using the function f.
        mapRewriteRules(f): { formatters+: { settings+: { gofmt+: { 'rewrite-rules': std.map(f, super['rewrite-rules']) } } } },
        // Helpers to construct a single item of `rewrite-rules`.
        //
        // Apply the rewrite rules to the source before reformatting.
        rewriteRules: {
          withPattern(pattern): { pattern: pattern },
          withReplacement(replacement): { replacement: replacement },
        },
        // Apply the rewrite rules to the source before reformatting.
        withRewriteRules(rewriteRules): { formatters+: { settings+: { gofmt+: { 'rewrite-rules': if std.isArray(v=rewriteRules) then rewriteRules else [rewriteRules] } } } },
        // Apply the rewrite rules to the source before reformatting.
        //
        // **Note:** This function appends passed data to existing values
        withRewriteRulesMixin(rewriteRules): { formatters+: { settings+: { gofmt+: { 'rewrite-rules'+: if std.isArray(v=rewriteRules) then rewriteRules else [rewriteRules] } } } },
        // Simplify code.
        //
        // Default: `true`
        withSimplify(simplify): { formatters+: { settings+: { gofmt+: { simplify: simplify } } } },
      },
      gofumpt: {
        // Choose whether or not to use the extra rules that are disabled by default.
        //
        // Default: `false`
        withExtraRules(extraRules): { formatters+: { settings+: { gofumpt+: { 'extra-rules': extraRules } } } },
        // Module path which contains the source code being formatted.
        withModulePath(modulePath): { formatters+: { settings+: { gofumpt+: { 'module-path': modulePath } } } },
      },
      goimports: {
        // Transforms each element using the function f.
        mapLocalPrefixes(f): { formatters+: { settings+: { goimports+: { 'local-prefixes': std.map(f, super['local-prefixes']) } } } },
        // Put imports beginning with prefix after 3rd-party packages. It is a list of prefixes.
        withLocalPrefixes(localPrefixes): { formatters+: { settings+: { goimports+: { 'local-prefixes': if std.isArray(v=localPrefixes) then localPrefixes else [localPrefixes] } } } },
        // Put imports beginning with prefix after 3rd-party packages. It is a list of prefixes.
        //
        // **Note:** This function appends passed data to existing values
        withLocalPrefixesMixin(localPrefixes): { formatters+: { settings+: { goimports+: { 'local-prefixes'+: if std.isArray(v=localPrefixes) then localPrefixes else [localPrefixes] } } } },
      },
      golines: {
        // Default: `true`
        withChainSplitDots(chainSplitDots): { formatters+: { settings+: { golines+: { 'chain-split-dots': chainSplitDots } } } },
        // Default: `100`
        withMaxLen(maxLen): { formatters+: { settings+: { golines+: { 'max-len': maxLen } } } },
        // Default: `true`
        withReformatTags(reformatTags): { formatters+: { settings+: { golines+: { 'reformat-tags': reformatTags } } } },
        // Default: `false`
        withShortenComments(shortenComments): { formatters+: { settings+: { golines+: { 'shorten-comments': shortenComments } } } },
        // Default: `4`
        withTabLen(tabLen): { formatters+: { settings+: { golines+: { 'tab-len': tabLen } } } },
      },
      withGci(gci): { formatters+: { settings+: { gci: gci } } },
      // **Note:** This function merges passed data with existing values
      withGciMixin(gci): { formatters+: { settings+: { gci+: gci } } },
      withGofmt(gofmt): { formatters+: { settings+: { gofmt: gofmt } } },
      // **Note:** This function merges passed data with existing values
      withGofmtMixin(gofmt): { formatters+: { settings+: { gofmt+: gofmt } } },
      withGofumpt(gofumpt): { formatters+: { settings+: { gofumpt: gofumpt } } },
      // **Note:** This function merges passed data with existing values
      withGofumptMixin(gofumpt): { formatters+: { settings+: { gofumpt+: gofumpt } } },
      withGoimports(goimports): { formatters+: { settings+: { goimports: goimports } } },
      // **Note:** This function merges passed data with existing values
      withGoimportsMixin(goimports): { formatters+: { settings+: { goimports+: goimports } } },
      withGolines(golines): { formatters+: { settings+: { golines: golines } } },
      // **Note:** This function merges passed data with existing values
      withGolinesMixin(golines): { formatters+: { settings+: { golines+: golines } } },
    },
    // List of enabled formatters.
    withEnable(enable): { formatters+: { enable: if std.isArray(v=enable) then enable else [enable] } },
    // List of enabled formatters.
    //
    // **Note:** This function appends passed data to existing values
    withEnableMixin(enable): { formatters+: { enable+: if std.isArray(v=enable) then enable else [enable] } },
    withExclusions(exclusions): { formatters+: { exclusions: exclusions } },
    // **Note:** This function merges passed data with existing values
    withExclusionsMixin(exclusions): { formatters+: { exclusions+: exclusions } },
    withSettings(settings): { formatters+: { settings: settings } },
    // **Note:** This function merges passed data with existing values
    withSettingsMixin(settings): { formatters+: { settings+: settings } },
  },
  issues: {
    // Apply the fixes detected by the linters and formatters (if it's supported by the linter).
    //
    // Default: `false`
    withFix(fix): { issues+: { fix: fix } },
    // Maximum issues count per one linter. Set to 0 to disable.
    //
    // Default: `50`
    withMaxIssuesPerLinter(maxIssuesPerLinter): { issues+: { 'max-issues-per-linter': maxIssuesPerLinter } },
    // Maximum count of issues with the same text. Set to 0 to disable.
    //
    // Default: `3`
    withMaxSameIssues(maxSameIssues): { issues+: { 'max-same-issues': maxSameIssues } },
    // Show only new issues: if there are unstaged changes or untracked files, only those changes are analyzed, else only changes in HEAD~ are analyzed.
    //
    // Default: `false`
    withNew(new): { issues+: { new: new } },
    // Show only new issues created after the best common ancestor (merge-base against HEAD).
    withNewFromMergeBase(newFromMergeBase): { issues+: { 'new-from-merge-base': newFromMergeBase } },
    // Show only new issues created in git patch with this file path.
    withNewFromPatch(newFromPatch): { issues+: { 'new-from-patch': newFromPatch } },
    // Show only new issues created after this git revision.
    withNewFromRev(newFromRev): { issues+: { 'new-from-rev': newFromRev } },
    // Make issues output unique by line.
    //
    // Default: `true`
    withUniqByLine(uniqByLine): { issues+: { 'uniq-by-line': uniqByLine } },
    // Show issues in any part of update files (requires new-from-rev or new-from-patch).
    //
    // Default: `false`
    withWholeFiles(wholeFiles): { issues+: { 'whole-files': wholeFiles } },
  },
  linters: {
    exclusions: {
      // Transforms each element using the function f.
      mapPaths(f): { linters+: { exclusions+: { paths: std.map(f, super.paths) } } },
      // Transforms each element using the function f.
      mapPathsExcept(f): { linters+: { exclusions+: { 'paths-except': std.map(f, super['paths-except']) } } },
      // Transforms each element using the function f.
      mapPresets(f): { linters+: { exclusions+: { presets: std.map(f, super.presets) } } },
      // Transforms each element using the function f.
      mapRules(f): { linters+: { exclusions+: { rules: std.map(f, super.rules) } } },
      // Helpers to construct a single item of `rules`.
      rules: {
        // Transforms each element using the function f.
        mapLinters(f): { linters: std.map(f, super.linters) },
        withLinters(linters): { linters: if std.isArray(v=linters) then linters else [linters] },
        // **Note:** This function appends passed data to existing values
        withLintersMixin(linters): { linters+: if std.isArray(v=linters) then linters else [linters] },
        withPath(path): { path: path },
        withPathExcept(pathExcept): { 'path-except': pathExcept },
        withSource(source): { source: source },
        withText(text): { text: text },
      },
      // Allowed values: `"strict"`, `"lax"`, `"disable"`
      //
      // Default: `"strict"`
      withGenerated(generated): { linters+: { exclusions+: { generated: generated } } },
      withPaths(paths): { linters+: { exclusions+: { paths: if std.isArray(v=paths) then paths else [paths] } } },
      withPathsExcept(pathsExcept): { linters+: { exclusions+: { 'paths-except': if std.isArray(v=pathsExcept) then pathsExcept else [pathsExcept] } } },
      // **Note:** This function appends passed data to existing values
      withPathsExceptMixin(pathsExcept): { linters+: { exclusions+: { 'paths-except'+: if std.isArray(v=pathsExcept) then pathsExcept else [pathsExcept] } } },
      // **Note:** This function appends passed data to existing values
      withPathsMixin(paths): { linters+: { exclusions+: { paths+: if std.isArray(v=paths) then paths else [paths] } } },
      withPresets(presets): { linters+: { exclusions+: { presets: if std.isArray(v=presets) then presets else [presets] } } },
      // **Note:** This function appends passed data to existing values
      withPresetsMixin(presets): { linters+: { exclusions+: { presets+: if std.isArray(v=presets) then presets else [presets] } } },
      withRules(rules): { linters+: { exclusions+: { rules: if std.isArray(v=rules) then rules else [rules] } } },
      // **Note:** This function appends passed data to existing values
      withRulesMixin(rules): { linters+: { exclusions+: { rules+: if std.isArray(v=rules) then rules else [rules] } } },
      // Default: `false`
      withWarnUnused(warnUnused): { linters+: { exclusions+: { 'warn-unused': warnUnused } } },
    },
    // Transforms each element using the function f.
    mapDisable(f): { linters+: { disable: std.map(f, super.disable) } },
    // Transforms each element using the function f.
    mapEnable(f): { linters+: { enable: std.map(f, super.enable) } },
    // All available settings of specific linters.
    settings: {
      asasalint: {
        // Transforms each element using the function f.
        mapExclude(f): { linters+: { settings+: { asasalint+: { exclude: std.map(f, super.exclude) } } } },
        // To specify a set of function names to exclude.
        withExclude(exclude): { linters+: { settings+: { asasalint+: { exclude: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // To specify a set of function names to exclude.
        //
        // **Note:** This function appends passed data to existing values
        withExcludeMixin(exclude): { linters+: { settings+: { asasalint+: { exclude+: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // To enable/disable the asasalint builtin exclusions of function names.
        //
        // Default: `true`
        withUseBuiltinExclusions(useBuiltinExclusions): { linters+: { settings+: { asasalint+: { 'use-builtin-exclusions': useBuiltinExclusions } } } },
      },
      bidichk: {
        // Disallow: FIRST-STRONG-ISOLATE
        //
        // Default: `false`
        withFirstStrongIsolate(firstStrongIsolate): { linters+: { settings+: { bidichk+: { 'first-strong-isolate': firstStrongIsolate } } } },
        // Disallow: LEFT-TO-RIGHT-EMBEDDING
        //
        // Default: `false`
        withLeftToRightEmbedding(leftToRightEmbedding): { linters+: { settings+: { bidichk+: { 'left-to-right-embedding': leftToRightEmbedding } } } },
        // Disallow: LEFT-TO-RIGHT-ISOLATE
        //
        // Default: `false`
        withLeftToRightIsolate(leftToRightIsolate): { linters+: { settings+: { bidichk+: { 'left-to-right-isolate': leftToRightIsolate } } } },
        // Disallow: LEFT-TO-RIGHT-OVERRIDE
        //
        // Default: `false`
        withLeftToRightOverride(leftToRightOverride): { linters+: { settings+: { bidichk+: { 'left-to-right-override': leftToRightOverride } } } },
        // Disallow: POP-DIRECTIONAL-FORMATTING
        //
        // Default: `false`
        withPopDirectionalFormatting(popDirectionalFormatting): { linters+: { settings+: { bidichk+: { 'pop-directional-formatting': popDirectionalFormatting } } } },
        // Disallow: POP-DIRECTIONAL-ISOLATE
        //
        // Default: `false`
        withPopDirectionalIsolate(popDirectionalIsolate): { linters+: { settings+: { bidichk+: { 'pop-directional-isolate': popDirectionalIsolate } } } },
        // Disallow: RIGHT-TO-LEFT-EMBEDDING
        //
        // Default: `false`
        withRightToLeftEmbedding(rightToLeftEmbedding): { linters+: { settings+: { bidichk+: { 'right-to-left-embedding': rightToLeftEmbedding } } } },
        // Disallow: RIGHT-TO-LEFT-ISOLATE
        //
        // Default: `false`
        withRightToLeftIsolate(rightToLeftIsolate): { linters+: { settings+: { bidichk+: { 'right-to-left-isolate': rightToLeftIsolate } } } },
        // Disallow: RIGHT-TO-LEFT-OVERRIDE
        //
        // Default: `false`
        withRightToLeftOverride(rightToLeftOverride): { linters+: { settings+: { bidichk+: { 'right-to-left-override': rightToLeftOverride } } } },
      },
      bodyclose: {
        // Check that the response body is consumed.
        //
        // Default: `false`
        withCheckConsumption(checkConsumption): { linters+: { settings+: { bodyclose+: { 'check-consumption': checkConsumption } } } },
      },
      copyloopvar: {
        // Default: `false`
        withCheckAlias(checkAlias): { linters+: { settings+: { copyloopvar+: { 'check-alias': checkAlias } } } },
      },
      cyclop: {
        // Max complexity the function can have
        //
        // Default: `10`
        withMaxComplexity(maxComplexity): { linters+: { settings+: { cyclop+: { 'max-complexity': maxComplexity } } } },
        // Max average complexity in package
        //
        // Default: `0`
        withPackageAverage(packageAverage): { linters+: { settings+: { cyclop+: { 'package-average': packageAverage } } } },
      },
      decorder: {
        // Transforms each element using the function f.
        mapDecOrder(f): { linters+: { settings+: { decorder+: { 'dec-order': std.map(f, super['dec-order']) } } } },
        // Default: `[["type","const","var","func"]]`
        withDecOrder(decOrder): { linters+: { settings+: { decorder+: { 'dec-order': if std.isArray(v=decOrder) then decOrder else [decOrder] } } } },
        // Default: `[["type","const","var","func"]]`
        //
        // **Note:** This function appends passed data to existing values
        withDecOrderMixin(decOrder): { linters+: { settings+: { decorder+: { 'dec-order'+: if std.isArray(v=decOrder) then decOrder else [decOrder] } } } },
        // Const declarations will be ignored for dec num check
        //
        // Default: `true`
        withDisableConstDecNumCheck(disableConstDecNumCheck): { linters+: { settings+: { decorder+: { 'disable-const-dec-num-check': disableConstDecNumCheck } } } },
        // Multiple global type, const and var declarations are allowed
        //
        // Default: `true`
        withDisableDecNumCheck(disableDecNumCheck): { linters+: { settings+: { decorder+: { 'disable-dec-num-check': disableDecNumCheck } } } },
        // Order of declarations is not checked
        //
        // Default: `true`
        withDisableDecOrderCheck(disableDecOrderCheck): { linters+: { settings+: { decorder+: { 'disable-dec-order-check': disableDecOrderCheck } } } },
        // Allow init func to be anywhere in file
        //
        // Default: `true`
        withDisableInitFuncFirstCheck(disableInitFuncFirstCheck): { linters+: { settings+: { decorder+: { 'disable-init-func-first-check': disableInitFuncFirstCheck } } } },
        // Type declarations will be ignored for dec num check
        //
        // Default: `true`
        withDisableTypeDecNumCheck(disableTypeDecNumCheck): { linters+: { settings+: { decorder+: { 'disable-type-dec-num-check': disableTypeDecNumCheck } } } },
        // Var declarations will be ignored for dec num check
        //
        // Default: `true`
        withDisableVarDecNumCheck(disableVarDecNumCheck): { linters+: { settings+: { decorder+: { 'disable-var-dec-num-check': disableVarDecNumCheck } } } },
        // Underscore vars (vars with "_" as the name) will be ignored at all checks
        //
        // Default: `true`
        withIgnoreUnderscoreVars(ignoreUnderscoreVars): { linters+: { settings+: { decorder+: { 'ignore-underscore-vars': ignoreUnderscoreVars } } } },
      },
      depguard: {
        // Rules to apply.
        withRules(rules): { linters+: { settings+: { depguard+: { rules: rules } } } },
        // Rules to apply.
        //
        // **Note:** This function merges passed data with existing values
        withRulesMixin(rules): { linters+: { settings+: { depguard+: { rules+: rules } } } },
      },
      dogsled: {
        // Check assignments with too many blank identifiers.
        //
        // Default: `2`
        withMaxBlankIdentifiers(maxBlankIdentifiers): { linters+: { settings+: { dogsled+: { 'max-blank-identifiers': maxBlankIdentifiers } } } },
      },
      dupl: {
        // Tokens count to trigger issue.
        //
        // Default: `150`
        withThreshold(threshold): { linters+: { settings+: { dupl+: { threshold: threshold } } } },
      },
      dupword: {
        // Transforms each element using the function f.
        mapIgnore(f): { linters+: { settings+: { dupword+: { ignore: std.map(f, super.ignore) } } } },
        // Transforms each element using the function f.
        mapKeywords(f): { linters+: { settings+: { dupword+: { keywords: std.map(f, super.keywords) } } } },
        // Checks only comments, skip strings.
        //
        // Default: `false`
        withCommentsOnly(commentsOnly): { linters+: { settings+: { dupword+: { 'comments-only': commentsOnly } } } },
        // Keywords used to ignore detection.
        withIgnore(ignore): { linters+: { settings+: { dupword+: { ignore: if std.isArray(v=ignore) then ignore else [ignore] } } } },
        // Keywords used to ignore detection.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreMixin(ignore): { linters+: { settings+: { dupword+: { ignore+: if std.isArray(v=ignore) then ignore else [ignore] } } } },
        // Keywords for detecting duplicate words. If this list is not empty, only the words defined in this list will be detected.
        withKeywords(keywords): { linters+: { settings+: { dupword+: { keywords: if std.isArray(v=keywords) then keywords else [keywords] } } } },
        // Keywords for detecting duplicate words. If this list is not empty, only the words defined in this list will be detected.
        //
        // **Note:** This function appends passed data to existing values
        withKeywordsMixin(keywords): { linters+: { settings+: { dupword+: { keywords+: if std.isArray(v=keywords) then keywords else [keywords] } } } },
      },
      embeddedstructfieldcheck: {
        // Checks that there is an empty space between the embedded fields and regular fields.
        //
        // Default: `false`
        withEmptyLine(emptyLine): { linters+: { settings+: { embeddedstructfieldcheck+: { 'empty-line': emptyLine } } } },
        // Checks that sync.Mutex and sync.RWMutex are not used as embedded fields.
        //
        // Default: `false`
        withForbidMutex(forbidMutex): { linters+: { settings+: { embeddedstructfieldcheck+: { 'forbid-mutex': forbidMutex } } } },
      },
      errcheck: {
        // Transforms each element using the function f.
        mapExcludeFunctions(f): { linters+: { settings+: { errcheck+: { 'exclude-functions': std.map(f, super['exclude-functions']) } } } },
        // Report about assignment of errors to blank identifier
        //
        // Default: `false`
        withCheckBlank(checkBlank): { linters+: { settings+: { errcheck+: { 'check-blank': checkBlank } } } },
        // Report about not checking errors in type assertions, i.e.: `a := b.(MyStruct)`
        //
        // Default: `false`
        withCheckTypeAssertions(checkTypeAssertions): { linters+: { settings+: { errcheck+: { 'check-type-assertions': checkTypeAssertions } } } },
        // To disable the errcheck built-in exclude list
        //
        // Default: `false`
        withDisableDefaultExclusions(disableDefaultExclusions): { linters+: { settings+: { errcheck+: { 'disable-default-exclusions': disableDefaultExclusions } } } },
        // List of functions to exclude from checking, where each entry is a single function to exclude
        withExcludeFunctions(excludeFunctions): { linters+: { settings+: { errcheck+: { 'exclude-functions': if std.isArray(v=excludeFunctions) then excludeFunctions else [excludeFunctions] } } } },
        // List of functions to exclude from checking, where each entry is a single function to exclude
        //
        // **Note:** This function appends passed data to existing values
        withExcludeFunctionsMixin(excludeFunctions): { linters+: { settings+: { errcheck+: { 'exclude-functions'+: if std.isArray(v=excludeFunctions) then excludeFunctions else [excludeFunctions] } } } },
        // Display function signature instead of selector
        //
        // Default: `false`
        withVerbose(verbose): { linters+: { settings+: { errcheck+: { verbose: verbose } } } },
      },
      errchkjson: {
        // Default: `false`
        withCheckErrorFreeEncoding(checkErrorFreeEncoding): { linters+: { settings+: { errchkjson+: { 'check-error-free-encoding': checkErrorFreeEncoding } } } },
        // Issue on struct that doesn't have exported fields.
        //
        // Default: `false`
        withReportNoExported(reportNoExported): { linters+: { settings+: { errchkjson+: { 'report-no-exported': reportNoExported } } } },
      },
      errorlint: {
        // Helpers to construct a single item of `allowed-errors`.
        allowedErrors: {
          withErr(err): { err: err },
          withFun(fun): { fun: fun },
        },
        // Helpers to construct a single item of `allowed-errors-wildcard`.
        allowedErrorsWildcard: {
          withErr(err): { err: err },
          withFun(fun): { fun: fun },
        },
        // Transforms each element using the function f.
        mapAllowedErrors(f): { linters+: { settings+: { errorlint+: { 'allowed-errors': std.map(f, super['allowed-errors']) } } } },
        // Transforms each element using the function f.
        mapAllowedErrorsWildcard(f): { linters+: { settings+: { errorlint+: { 'allowed-errors-wildcard': std.map(f, super['allowed-errors-wildcard']) } } } },
        withAllowedErrors(allowedErrors): { linters+: { settings+: { errorlint+: { 'allowed-errors': if std.isArray(v=allowedErrors) then allowedErrors else [allowedErrors] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowedErrorsMixin(allowedErrors): { linters+: { settings+: { errorlint+: { 'allowed-errors'+: if std.isArray(v=allowedErrors) then allowedErrors else [allowedErrors] } } } },
        withAllowedErrorsWildcard(allowedErrorsWildcard): { linters+: { settings+: { errorlint+: { 'allowed-errors-wildcard': if std.isArray(v=allowedErrorsWildcard) then allowedErrorsWildcard else [allowedErrorsWildcard] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowedErrorsWildcardMixin(allowedErrorsWildcard): { linters+: { settings+: { errorlint+: { 'allowed-errors-wildcard'+: if std.isArray(v=allowedErrorsWildcard) then allowedErrorsWildcard else [allowedErrorsWildcard] } } } },
        // Check for plain type assertions and type switches.
        //
        // Default: `true`
        withAsserts(asserts): { linters+: { settings+: { errorlint+: { asserts: asserts } } } },
        // Check for plain error comparisons
        //
        // Default: `true`
        withComparison(comparison): { linters+: { settings+: { errorlint+: { comparison: comparison } } } },
        // Check whether fmt.Errorf uses the %w verb for formatting errors
        //
        // Default: `true`
        withErrorf(errorf): { linters+: { settings+: { errorlint+: { errorf: errorf } } } },
        // Permit more than 1 %w verb, valid per Go 1.20
        //
        // Default: `true`
        withErrorfMulti(errorfMulti): { linters+: { settings+: { errorlint+: { 'errorf-multi': errorfMulti } } } },
      },
      exhaustive: {
        // Transforms each element using the function f.
        mapCheck(f): { linters+: { settings+: { exhaustive+: { check: std.map(f, super.check) } } } },
        // Program elements to check for exhaustiveness.
        withCheck(check): { linters+: { settings+: { exhaustive+: { check: if std.isArray(v=check) then check else [check] } } } },
        // Program elements to check for exhaustiveness.
        //
        // **Note:** This function appends passed data to existing values
        withCheckMixin(check): { linters+: { settings+: { exhaustive+: { check+: if std.isArray(v=check) then check else [check] } } } },
        // Switch statement requires default case even if exhaustive.
        //
        // Default: `false`
        withDefaultCaseRequired(defaultCaseRequired): { linters+: { settings+: { exhaustive+: { 'default-case-required': defaultCaseRequired } } } },
        // Presence of `default` case in switch statements satisfies exhaustiveness, even if all enum members are not listed.
        //
        // Default: `false`
        withDefaultSignifiesExhaustive(defaultSignifiesExhaustive): { linters+: { settings+: { exhaustive+: { 'default-signifies-exhaustive': defaultSignifiesExhaustive } } } },
        // Only run exhaustive check on map literals with "//exhaustive:enforce" comment.
        //
        // Default: `false`
        withExplicitExhaustiveMap(explicitExhaustiveMap): { linters+: { settings+: { exhaustive+: { 'explicit-exhaustive-map': explicitExhaustiveMap } } } },
        // Only run exhaustive check on switches with "//exhaustive:enforce" comment.
        //
        // Default: `false`
        withExplicitExhaustiveSwitch(explicitExhaustiveSwitch): { linters+: { settings+: { exhaustive+: { 'explicit-exhaustive-switch': explicitExhaustiveSwitch } } } },
        // Enum members matching `regex` do not have to be listed in switch statements to satisfy exhaustiveness
        withIgnoreEnumMembers(ignoreEnumMembers): { linters+: { settings+: { exhaustive+: { 'ignore-enum-members': ignoreEnumMembers } } } },
        // Enum types matching the supplied regex do not have to be listed in switch statements to satisfy exhaustiveness.
        withIgnoreEnumTypes(ignoreEnumTypes): { linters+: { settings+: { exhaustive+: { 'ignore-enum-types': ignoreEnumTypes } } } },
        // Consider enums only in package scopes, not in inner scopes.
        //
        // Default: `false`
        withPackageScopeOnly(packageScopeOnly): { linters+: { settings+: { exhaustive+: { 'package-scope-only': packageScopeOnly } } } },
      },
      exhaustruct: {
        // Transforms each element using the function f.
        mapAllowEmptyRx(f): { linters+: { settings+: { exhaustruct+: { 'allow-empty-rx': std.map(f, super['allow-empty-rx']) } } } },
        // Transforms each element using the function f.
        mapExclude(f): { linters+: { settings+: { exhaustruct+: { exclude: std.map(f, super.exclude) } } } },
        // Transforms each element using the function f.
        mapInclude(f): { linters+: { settings+: { exhaustruct+: { include: std.map(f, super.include) } } } },
        // Allows empty structures, effectively excluding them from the check.
        //
        // Default: `false`
        withAllowEmpty(allowEmpty): { linters+: { settings+: { exhaustruct+: { 'allow-empty': allowEmpty } } } },
        // Allows empty structures in variable declarations.
        //
        // Default: `false`
        withAllowEmptyDeclarations(allowEmptyDeclarations): { linters+: { settings+: { exhaustruct+: { 'allow-empty-declarations': allowEmptyDeclarations } } } },
        // Allows empty structures in return statements.
        //
        // Default: `false`
        withAllowEmptyReturns(allowEmptyReturns): { linters+: { settings+: { exhaustruct+: { 'allow-empty-returns': allowEmptyReturns } } } },
        // List of regular expressions to match type names that should be allowed to be empty.
        withAllowEmptyRx(allowEmptyRx): { linters+: { settings+: { exhaustruct+: { 'allow-empty-rx': if std.isArray(v=allowEmptyRx) then allowEmptyRx else [allowEmptyRx] } } } },
        // List of regular expressions to match type names that should be allowed to be empty.
        //
        // **Note:** This function appends passed data to existing values
        withAllowEmptyRxMixin(allowEmptyRx): { linters+: { settings+: { exhaustruct+: { 'allow-empty-rx'+: if std.isArray(v=allowEmptyRx) then allowEmptyRx else [allowEmptyRx] } } } },
        // List of regular expressions to exclude struct packages and names from check.
        withExclude(exclude): { linters+: { settings+: { exhaustruct+: { exclude: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // List of regular expressions to exclude struct packages and names from check.
        //
        // **Note:** This function appends passed data to existing values
        withExcludeMixin(exclude): { linters+: { settings+: { exhaustruct+: { exclude+: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // List of regular expressions to match struct packages and names.
        withInclude(include): { linters+: { settings+: { exhaustruct+: { include: if std.isArray(v=include) then include else [include] } } } },
        // List of regular expressions to match struct packages and names.
        //
        // **Note:** This function appends passed data to existing values
        withIncludeMixin(include): { linters+: { settings+: { exhaustruct+: { include+: if std.isArray(v=include) then include else [include] } } } },
      },
      fatcontext: {
        // Check for potential fat contexts in struct pointers.
        //
        // Default: `false`
        withCheckStructPointers(checkStructPointers): { linters+: { settings+: { fatcontext+: { 'check-struct-pointers': checkStructPointers } } } },
      },
      forbidigo: {
        // Helpers to construct a single item of `forbid`.
        //
        // List of identifiers to forbid (written using `regexp`)
        forbid: {
          // Message
          withMsg(msg): { msg: msg },
          // Pattern
          withPattern(pattern): { pattern: pattern },
          // Package
          withPkg(pkg): { pkg: pkg },
        },
        // Transforms each element using the function f.
        mapForbid(f): { linters+: { settings+: { forbidigo+: { forbid: std.map(f, super.forbid) } } } },
        // Instead of matching the literal source code, use type information to replace expressions with strings that contain the package name and (for methods and fields) the type name.
        //
        // Default: `true`
        withAnalyzeTypes(analyzeTypes): { linters+: { settings+: { forbidigo+: { 'analyze-types': analyzeTypes } } } },
        // Exclude code in godoc examples.
        //
        // Default: `true`
        withExcludeGodocExamples(excludeGodocExamples): { linters+: { settings+: { forbidigo+: { 'exclude-godoc-examples': excludeGodocExamples } } } },
        // List of identifiers to forbid (written using `regexp`)
        withForbid(forbid): { linters+: { settings+: { forbidigo+: { forbid: if std.isArray(v=forbid) then forbid else [forbid] } } } },
        // List of identifiers to forbid (written using `regexp`)
        //
        // **Note:** This function appends passed data to existing values
        withForbidMixin(forbid): { linters+: { settings+: { forbidigo+: { forbid+: if std.isArray(v=forbid) then forbid else [forbid] } } } },
      },
      funcorder: {
        // Checks if the constructors and/or structure methods are sorted alphabetically.
        //
        // Default: `false`
        withAlphabetical(alphabetical): { linters+: { settings+: { funcorder+: { alphabetical: alphabetical } } } },
        // Checks that constructors are placed after the structure declaration.
        //
        // Default: `true`
        withConstructor(constructor): { linters+: { settings+: { funcorder+: { constructor: constructor } } } },
        // Checks that exported functions are placed before unexported functions.
        //
        // Default: `false`
        withFunction(function_): { linters+: { settings+: { funcorder+: { 'function': function_ } } } },
        // Checks if the exported methods of a structure are placed before the non-exported ones.
        //
        // Default: `true`
        withStructMethod(structMethod): { linters+: { settings+: { funcorder+: { 'struct-method': structMethod } } } },
      },
      funlen: {
        // Ignore comments when counting lines.
        //
        // Default: `true`
        withIgnoreComments(ignoreComments): { linters+: { settings+: { funlen+: { 'ignore-comments': ignoreComments } } } },
        // Limit lines number per function.
        //
        // Default: `60`
        withLines(lines): { linters+: { settings+: { funlen+: { lines: lines } } } },
        // Limit statements number per function.
        //
        // Default: `40`
        withStatements(statements): { linters+: { settings+: { funlen+: { statements: statements } } } },
      },
      ginkgolinter: {
        // Don't trigger warnings for HaveLen(0).
        //
        // Default: `false`
        withAllowHavelenZero(allowHavelenZero): { linters+: { settings+: { ginkgolinter+: { 'allow-havelen-zero': allowHavelenZero } } } },
        // Trigger warning for ginkgo focus containers like FDescribe, FContext, FWhen or FIt.
        //
        // Default: `false`
        withForbidFocusContainer(forbidFocusContainer): { linters+: { settings+: { ginkgolinter+: { 'forbid-focus-container': forbidFocusContainer } } } },
        // Trigger a warning for variable assignments in ginkgo containers like `Describe`, `Context` and `When`, instead of in `BeforeEach()`.
        //
        // Default: `false`
        withForbidSpecPollution(forbidSpecPollution): { linters+: { settings+: { ginkgolinter+: { 'forbid-spec-pollution': forbidSpecPollution } } } },
        // Force adding assertion descriptions to gomega matchers.
        //
        // Default: `false`
        withForceAssertionDescription(forceAssertionDescription): { linters+: { settings+: { ginkgolinter+: { 'force-assertion-description': forceAssertionDescription } } } },
        // Force using `Expect` with `To`, `ToNot` or `NotTo`
        //
        // Default: `false`
        withForceExpectTo(forceExpectTo): { linters+: { settings+: { ginkgolinter+: { 'force-expect-to': forceExpectTo } } } },
        // Force using the Succeed matcher for error functions, and the HaveOccurred matcher for non-function error values.
        //
        // Default: `false`
        withForceSucceed(forceSucceed): { linters+: { settings+: { ginkgolinter+: { 'force-succeed': forceSucceed } } } },
        // Force using `ToNot`, `ShouldNot` instead of `To(Not())`.
        //
        // Default: `false`
        withForceTonot(forceTonot): { linters+: { settings+: { ginkgolinter+: { 'force-tonot': forceTonot } } } },
        // Suppress the function all in async assertion warning.
        //
        // Default: `false`
        withSuppressAsyncAssertion(suppressAsyncAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-async-assertion': suppressAsyncAssertion } } } },
        // Suppress the wrong comparison assertion warning.
        //
        // Default: `false`
        withSuppressCompareAssertion(suppressCompareAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-compare-assertion': suppressCompareAssertion } } } },
        // Suppress the wrong error assertion warning.
        //
        // Default: `false`
        withSuppressErrAssertion(suppressErrAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-err-assertion': suppressErrAssertion } } } },
        // Suppress the wrong length assertion warning.
        //
        // Default: `false`
        withSuppressLenAssertion(suppressLenAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-len-assertion': suppressLenAssertion } } } },
        // Suppress the wrong nil assertion warning.
        //
        // Default: `false`
        withSuppressNilAssertion(suppressNilAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-nil-assertion': suppressNilAssertion } } } },
        // Suppress warning for comparing values from different types, like int32 and uint32.
        //
        // Default: `false`
        withSuppressTypeCompareAssertion(suppressTypeCompareAssertion): { linters+: { settings+: { ginkgolinter+: { 'suppress-type-compare-assertion': suppressTypeCompareAssertion } } } },
        // Best effort validation of async intervals (timeout and polling).
        //
        // Default: `false`
        withValidateAsyncIntervals(validateAsyncIntervals): { linters+: { settings+: { ginkgolinter+: { 'validate-async-intervals': validateAsyncIntervals } } } },
      },
      gochecksumtype: {
        // Presence of `default` case in switch statements satisfies exhaustiveness, if all members are not listed.
        //
        // Default: `true`
        withDefaultSignifiesExhaustive(defaultSignifiesExhaustive): { linters+: { settings+: { gochecksumtype+: { 'default-signifies-exhaustive': defaultSignifiesExhaustive } } } },
        // Include shared interfaces in the exhaustiviness check.
        //
        // Default: `false`
        withIncludeSharedInterfaces(includeSharedInterfaces): { linters+: { settings+: { gochecksumtype+: { 'include-shared-interfaces': includeSharedInterfaces } } } },
      },
      gocognit: {
        // Minimal code complexity to report (we recommend 10-20).
        //
        // Default: `30`
        withMinComplexity(minComplexity): { linters+: { settings+: { gocognit+: { 'min-complexity': minComplexity } } } },
      },
      goconst: {
        // Transforms each element using the function f.
        mapIgnoreFunctions(f): { linters+: { settings+: { goconst+: { 'ignore-functions': std.map(f, super['ignore-functions']) } } } },
        // Transforms each element using the function f.
        mapIgnoreStringValues(f): { linters+: { settings+: { goconst+: { 'ignore-string-values': std.map(f, super['ignore-string-values']) } } } },
        // Evaluates of constant expressions like Prefix + "suffix"
        //
        // Default: `false`
        withEvalConstExpressions(evalConstExpressions): { linters+: { settings+: { goconst+: { 'eval-const-expressions': evalConstExpressions } } } },
        // Detects constants with identical values
        //
        // Default: `false`
        withFindDuplicates(findDuplicates): { linters+: { settings+: { goconst+: { 'find-duplicates': findDuplicates } } } },
        // Ignore when constant is not used as function argument
        //
        // Default: `true`
        withIgnoreCalls(ignoreCalls): { linters+: { settings+: { goconst+: { 'ignore-calls': ignoreCalls } } } },
        withIgnoreFunctions(ignoreFunctions): { linters+: { settings+: { goconst+: { 'ignore-functions': if std.isArray(v=ignoreFunctions) then ignoreFunctions else [ignoreFunctions] } } } },
        // **Note:** This function appends passed data to existing values
        withIgnoreFunctionsMixin(ignoreFunctions): { linters+: { settings+: { goconst+: { 'ignore-functions'+: if std.isArray(v=ignoreFunctions) then ignoreFunctions else [ignoreFunctions] } } } },
        // Exclude strings matching the given regular expression
        withIgnoreStringValues(ignoreStringValues): { linters+: { settings+: { goconst+: { 'ignore-string-values': if std.isArray(v=ignoreStringValues) then ignoreStringValues else [ignoreStringValues] } } } },
        // Exclude strings matching the given regular expression
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreStringValuesMixin(ignoreStringValues): { linters+: { settings+: { goconst+: { 'ignore-string-values'+: if std.isArray(v=ignoreStringValues) then ignoreStringValues else [ignoreStringValues] } } } },
        // Ignore strings from test files
        //
        // Default: `false`
        withIgnoreTests(ignoreTests): { linters+: { settings+: { goconst+: { 'ignore-tests': ignoreTests } } } },
        // Look for existing constants matching the values
        //
        // Default: `true`
        withMatchConstant(matchConstant): { linters+: { settings+: { goconst+: { 'match-constant': matchConstant } } } },
        // Maximum value, only works with `numbers`
        //
        // Default: `3`
        withMax(max): { linters+: { settings+: { goconst+: { max: max } } } },
        // Minimum value, only works with `numbers`
        //
        // Default: `3`
        withMin(min): { linters+: { settings+: { goconst+: { min: min } } } },
        // Minimum length of string constant.
        //
        // Default: `3`
        withMinLen(minLen): { linters+: { settings+: { goconst+: { 'min-len': minLen } } } },
        // Minimum occurrences count to trigger.
        //
        // Default: `3`
        withMinOccurrences(minOccurrences): { linters+: { settings+: { goconst+: { 'min-occurrences': minOccurrences } } } },
        // Search also for duplicated numbers.
        //
        // Default: `false`
        withNumbers(numbers): { linters+: { settings+: { goconst+: { numbers: numbers } } } },
      },
      gocritic: {
        // Transforms each element using the function f.
        mapDisabledChecks(f): { linters+: { settings+: { gocritic+: { 'disabled-checks': std.map(f, super['disabled-checks']) } } } },
        // Transforms each element using the function f.
        mapDisabledTags(f): { linters+: { settings+: { gocritic+: { 'disabled-tags': std.map(f, super['disabled-tags']) } } } },
        // Transforms each element using the function f.
        mapEnabledChecks(f): { linters+: { settings+: { gocritic+: { 'enabled-checks': std.map(f, super['enabled-checks']) } } } },
        // Transforms each element using the function f.
        mapEnabledTags(f): { linters+: { settings+: { gocritic+: { 'enabled-tags': std.map(f, super['enabled-tags']) } } } },
        // Settings passed to gocritic. Properties must be valid and enabled check names.
        settings: {
          captLocal: {
            // Default: `true`
            withParamsOnly(paramsOnly): { linters+: { settings+: { gocritic+: { settings+: { captLocal+: { paramsOnly: paramsOnly } } } } } },
          },
          commentedOutCode: {
            // Default: `15`
            withMinLength(minLength): { linters+: { settings+: { gocritic+: { settings+: { commentedOutCode+: { minLength: minLength } } } } } },
          },
          elseif: {
            // Default: `true`
            withSkipBalanced(skipBalanced): { linters+: { settings+: { gocritic+: { settings+: { elseif+: { skipBalanced: skipBalanced } } } } } },
          },
          hugeParam: {
            // Default: `80`
            withSizeThreshold(sizeThreshold): { linters+: { settings+: { gocritic+: { settings+: { hugeParam+: { sizeThreshold: sizeThreshold } } } } } },
          },
          ifElseChain: {
            // Default: `2`
            withMinThreshold(minThreshold): { linters+: { settings+: { gocritic+: { settings+: { ifElseChain+: { minThreshold: minThreshold } } } } } },
          },
          nestingReduce: {
            // Default: `5`
            withBodyWidth(bodyWidth): { linters+: { settings+: { gocritic+: { settings+: { nestingReduce+: { bodyWidth: bodyWidth } } } } } },
          },
          rangeExprCopy: {
            // Default: `512`
            withSizeThreshold(sizeThreshold): { linters+: { settings+: { gocritic+: { settings+: { rangeExprCopy+: { sizeThreshold: sizeThreshold } } } } } },
            // Default: `true`
            withSkipTestFuncs(skipTestFuncs): { linters+: { settings+: { gocritic+: { settings+: { rangeExprCopy+: { skipTestFuncs: skipTestFuncs } } } } } },
          },
          rangeValCopy: {
            // Default: `128`
            withSizeThreshold(sizeThreshold): { linters+: { settings+: { gocritic+: { settings+: { rangeValCopy+: { sizeThreshold: sizeThreshold } } } } } },
            // Default: `true`
            withSkipTestFuncs(skipTestFuncs): { linters+: { settings+: { gocritic+: { settings+: { rangeValCopy+: { skipTestFuncs: skipTestFuncs } } } } } },
          },
          ruleguard: {
            withDebug(debug): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: { debug: debug } } } } } },
            withDisable(disable): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: { disable: disable } } } } } },
            withEnable(enable): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: { enable: enable } } } } } },
            withFailOn(failOn): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: { failOn: failOn } } } } } },
            withRules(rules): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: { rules: rules } } } } } },
          },
          tooManyResultsChecker: {
            // Default: `5`
            withMaxResults(maxResults): { linters+: { settings+: { gocritic+: { settings+: { tooManyResultsChecker+: { maxResults: maxResults } } } } } },
          },
          truncateCmp: {
            // Default: `true`
            withSkipArchDependent(skipArchDependent): { linters+: { settings+: { gocritic+: { settings+: { truncateCmp+: { skipArchDependent: skipArchDependent } } } } } },
          },
          underef: {
            // Default: `true`
            withSkipRecvDeref(skipRecvDeref): { linters+: { settings+: { gocritic+: { settings+: { underef+: { skipRecvDeref: skipRecvDeref } } } } } },
          },
          unnamedResult: {
            // Default: `false`
            withCheckExported(checkExported): { linters+: { settings+: { gocritic+: { settings+: { unnamedResult+: { checkExported: checkExported } } } } } },
          },
          withCaptLocal(captLocal): { linters+: { settings+: { gocritic+: { settings+: { captLocal: captLocal } } } } },
          // **Note:** This function merges passed data with existing values
          withCaptLocalMixin(captLocal): { linters+: { settings+: { gocritic+: { settings+: { captLocal+: captLocal } } } } },
          withCommentedOutCode(commentedOutCode): { linters+: { settings+: { gocritic+: { settings+: { commentedOutCode: commentedOutCode } } } } },
          // **Note:** This function merges passed data with existing values
          withCommentedOutCodeMixin(commentedOutCode): { linters+: { settings+: { gocritic+: { settings+: { commentedOutCode+: commentedOutCode } } } } },
          withElseif(elseif): { linters+: { settings+: { gocritic+: { settings+: { elseif: elseif } } } } },
          // **Note:** This function merges passed data with existing values
          withElseifMixin(elseif): { linters+: { settings+: { gocritic+: { settings+: { elseif+: elseif } } } } },
          withHugeParam(hugeParam): { linters+: { settings+: { gocritic+: { settings+: { hugeParam: hugeParam } } } } },
          // **Note:** This function merges passed data with existing values
          withHugeParamMixin(hugeParam): { linters+: { settings+: { gocritic+: { settings+: { hugeParam+: hugeParam } } } } },
          withIfElseChain(ifElseChain): { linters+: { settings+: { gocritic+: { settings+: { ifElseChain: ifElseChain } } } } },
          // **Note:** This function merges passed data with existing values
          withIfElseChainMixin(ifElseChain): { linters+: { settings+: { gocritic+: { settings+: { ifElseChain+: ifElseChain } } } } },
          withNestingReduce(nestingReduce): { linters+: { settings+: { gocritic+: { settings+: { nestingReduce: nestingReduce } } } } },
          // **Note:** This function merges passed data with existing values
          withNestingReduceMixin(nestingReduce): { linters+: { settings+: { gocritic+: { settings+: { nestingReduce+: nestingReduce } } } } },
          withRangeExprCopy(rangeExprCopy): { linters+: { settings+: { gocritic+: { settings+: { rangeExprCopy: rangeExprCopy } } } } },
          // **Note:** This function merges passed data with existing values
          withRangeExprCopyMixin(rangeExprCopy): { linters+: { settings+: { gocritic+: { settings+: { rangeExprCopy+: rangeExprCopy } } } } },
          withRangeValCopy(rangeValCopy): { linters+: { settings+: { gocritic+: { settings+: { rangeValCopy: rangeValCopy } } } } },
          // **Note:** This function merges passed data with existing values
          withRangeValCopyMixin(rangeValCopy): { linters+: { settings+: { gocritic+: { settings+: { rangeValCopy+: rangeValCopy } } } } },
          withRuleguard(ruleguard): { linters+: { settings+: { gocritic+: { settings+: { ruleguard: ruleguard } } } } },
          // **Note:** This function merges passed data with existing values
          withRuleguardMixin(ruleguard): { linters+: { settings+: { gocritic+: { settings+: { ruleguard+: ruleguard } } } } },
          withTooManyResultsChecker(tooManyResultsChecker): { linters+: { settings+: { gocritic+: { settings+: { tooManyResultsChecker: tooManyResultsChecker } } } } },
          // **Note:** This function merges passed data with existing values
          withTooManyResultsCheckerMixin(tooManyResultsChecker): { linters+: { settings+: { gocritic+: { settings+: { tooManyResultsChecker+: tooManyResultsChecker } } } } },
          withTruncateCmp(truncateCmp): { linters+: { settings+: { gocritic+: { settings+: { truncateCmp: truncateCmp } } } } },
          // **Note:** This function merges passed data with existing values
          withTruncateCmpMixin(truncateCmp): { linters+: { settings+: { gocritic+: { settings+: { truncateCmp+: truncateCmp } } } } },
          withUnderef(underef): { linters+: { settings+: { gocritic+: { settings+: { underef: underef } } } } },
          // **Note:** This function merges passed data with existing values
          withUnderefMixin(underef): { linters+: { settings+: { gocritic+: { settings+: { underef+: underef } } } } },
          withUnnamedResult(unnamedResult): { linters+: { settings+: { gocritic+: { settings+: { unnamedResult: unnamedResult } } } } },
          // **Note:** This function merges passed data with existing values
          withUnnamedResultMixin(unnamedResult): { linters+: { settings+: { gocritic+: { settings+: { unnamedResult+: unnamedResult } } } } },
        },
        // Default: `false`
        withDisableAll(disableAll): { linters+: { settings+: { gocritic+: { 'disable-all': disableAll } } } },
        // Which checks should be disabled.
        //
        // Default: `[]`
        withDisabledChecks(disabledChecks): { linters+: { settings+: { gocritic+: { 'disabled-checks': if std.isArray(v=disabledChecks) then disabledChecks else [disabledChecks] } } } },
        // Which checks should be disabled.
        //
        // Default: `[]`
        //
        // **Note:** This function appends passed data to existing values
        withDisabledChecksMixin(disabledChecks): { linters+: { settings+: { gocritic+: { 'disabled-checks'+: if std.isArray(v=disabledChecks) then disabledChecks else [disabledChecks] } } } },
        // Disable multiple checks by tags, run `GL_DEBUG=gocritic golangci-lint run` to see all tags and checks.
        withDisabledTags(disabledTags): { linters+: { settings+: { gocritic+: { 'disabled-tags': if std.isArray(v=disabledTags) then disabledTags else [disabledTags] } } } },
        // Disable multiple checks by tags, run `GL_DEBUG=gocritic golangci-lint run` to see all tags and checks.
        //
        // **Note:** This function appends passed data to existing values
        withDisabledTagsMixin(disabledTags): { linters+: { settings+: { gocritic+: { 'disabled-tags'+: if std.isArray(v=disabledTags) then disabledTags else [disabledTags] } } } },
        // Default: `false`
        withEnableAll(enableAll): { linters+: { settings+: { gocritic+: { 'enable-all': enableAll } } } },
        // Which checks should be enabled. By default, a list of stable checks is used. To see it, run `GL_DEBUG=gocritic golangci-lint run`.
        withEnabledChecks(enabledChecks): { linters+: { settings+: { gocritic+: { 'enabled-checks': if std.isArray(v=enabledChecks) then enabledChecks else [enabledChecks] } } } },
        // Which checks should be enabled. By default, a list of stable checks is used. To see it, run `GL_DEBUG=gocritic golangci-lint run`.
        //
        // **Note:** This function appends passed data to existing values
        withEnabledChecksMixin(enabledChecks): { linters+: { settings+: { gocritic+: { 'enabled-checks'+: if std.isArray(v=enabledChecks) then enabledChecks else [enabledChecks] } } } },
        // Enable multiple checks by tags, run `GL_DEBUG=gocritic golangci-lint run` to see all tags and checks.
        withEnabledTags(enabledTags): { linters+: { settings+: { gocritic+: { 'enabled-tags': if std.isArray(v=enabledTags) then enabledTags else [enabledTags] } } } },
        // Enable multiple checks by tags, run `GL_DEBUG=gocritic golangci-lint run` to see all tags and checks.
        //
        // **Note:** This function appends passed data to existing values
        withEnabledTagsMixin(enabledTags): { linters+: { settings+: { gocritic+: { 'enabled-tags'+: if std.isArray(v=enabledTags) then enabledTags else [enabledTags] } } } },
        // Settings passed to gocritic. Properties must be valid and enabled check names.
        withSettings(settings): { linters+: { settings+: { gocritic+: { settings: settings } } } },
        // Settings passed to gocritic. Properties must be valid and enabled check names.
        //
        // **Note:** This function merges passed data with existing values
        withSettingsMixin(settings): { linters+: { settings+: { gocritic+: { settings+: settings } } } },
      },
      gocyclo: {
        // Minimum code complexity to report (we recommend 10-20).
        //
        // Default: `30`
        withMinComplexity(minComplexity): { linters+: { settings+: { gocyclo+: { 'min-complexity': minComplexity } } } },
      },
      godoclint: {
        // Transforms each element using the function f.
        mapDisable(f): { linters+: { settings+: { godoclint+: { disable: std.map(f, super.disable) } } } },
        // Transforms each element using the function f.
        mapEnable(f): { linters+: { settings+: { godoclint+: { enable: std.map(f, super.enable) } } } },
        // A map for setting individual rule options.
        options: {
          maxLen: {
            // Maximum line length for godocs, not including the `//`, `/*` or `*/` tokens.
            //
            // Default: `77`
            withLength(length): { linters+: { settings+: { godoclint+: { options+: { 'max-len'+: { length: length } } } } } },
          },
          requireDoc: {
            // Ignore exported (public) symbols when applying the `require-doc` rule.
            //
            // Default: `false`
            withIgnoreExported(ignoreExported): { linters+: { settings+: { godoclint+: { options+: { 'require-doc'+: { 'ignore-exported': ignoreExported } } } } } },
            // Ignore unexported (private) symbols when applying the `require-doc` rule.
            //
            // Default: `true`
            withIgnoreUnexported(ignoreUnexported): { linters+: { settings+: { godoclint+: { options+: { 'require-doc'+: { 'ignore-unexported': ignoreUnexported } } } } } },
          },
          startWithName: {
            // Include unexported symbols when applying the `start-with-name` rule.
            //
            // Default: `false`
            withIncludeUnexported(includeUnexported): { linters+: { settings+: { godoclint+: { options+: { 'start-with-name'+: { 'include-unexported': includeUnexported } } } } } },
          },
          withMaxLen(maxLen): { linters+: { settings+: { godoclint+: { options+: { 'max-len': maxLen } } } } },
          // **Note:** This function merges passed data with existing values
          withMaxLenMixin(maxLen): { linters+: { settings+: { godoclint+: { options+: { 'max-len'+: maxLen } } } } },
          withRequireDoc(requireDoc): { linters+: { settings+: { godoclint+: { options+: { 'require-doc': requireDoc } } } } },
          // **Note:** This function merges passed data with existing values
          withRequireDocMixin(requireDoc): { linters+: { settings+: { godoclint+: { options+: { 'require-doc'+: requireDoc } } } } },
          withStartWithName(startWithName): { linters+: { settings+: { godoclint+: { options+: { 'start-with-name': startWithName } } } } },
          // **Note:** This function merges passed data with existing values
          withStartWithNameMixin(startWithName): { linters+: { settings+: { godoclint+: { options+: { 'start-with-name'+: startWithName } } } } },
        },
        // Default set of rules to enable.
        //
        // Allowed values: `"all"`, `"basic"`, `"none"`
        //
        // Default: `"basic"`
        withDefault(default): { linters+: { settings+: { godoclint+: { default: default } } } },
        // List of rules to disable.
        withDisable(disable): { linters+: { settings+: { godoclint+: { disable: if std.isArray(v=disable) then disable else [disable] } } } },
        // List of rules to disable.
        //
        // **Note:** This function appends passed data to existing values
        withDisableMixin(disable): { linters+: { settings+: { godoclint+: { disable+: if std.isArray(v=disable) then disable else [disable] } } } },
        // List of rules to enable in addition to the default set.
        withEnable(enable): { linters+: { settings+: { godoclint+: { enable: if std.isArray(v=enable) then enable else [enable] } } } },
        // List of rules to enable in addition to the default set.
        //
        // **Note:** This function appends passed data to existing values
        withEnableMixin(enable): { linters+: { settings+: { godoclint+: { enable+: if std.isArray(v=enable) then enable else [enable] } } } },
        // A map for setting individual rule options.
        withOptions(options): { linters+: { settings+: { godoclint+: { options: options } } } },
        // A map for setting individual rule options.
        //
        // **Note:** This function merges passed data with existing values
        withOptionsMixin(options): { linters+: { settings+: { godoclint+: { options+: options } } } },
      },
      godot: {
        // Transforms each element using the function f.
        mapExclude(f): { linters+: { settings+: { godot+: { exclude: std.map(f, super.exclude) } } } },
        // Check that each sentence starts with a capital letter.
        //
        // Default: `false`
        withCapital(capital): { linters+: { settings+: { godot+: { capital: capital } } } },
        // DEPRECATED: Check all top-level comments, not only declarations.
        //
        // Default: `false`
        withCheckAll(checkAll): { linters+: { settings+: { godot+: { 'check-all': checkAll } } } },
        // List of regexps for excluding particular comment lines from check.
        withExclude(exclude): { linters+: { settings+: { godot+: { exclude: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // List of regexps for excluding particular comment lines from check.
        //
        // **Note:** This function appends passed data to existing values
        withExcludeMixin(exclude): { linters+: { settings+: { godot+: { exclude+: if std.isArray(v=exclude) then exclude else [exclude] } } } },
        // Check that each sentence ends with a period.
        //
        // Default: `true`
        withPeriod(period): { linters+: { settings+: { godot+: { period: period } } } },
        // Comments to be checked.
        //
        // Allowed values: `"declarations"`, `"toplevel"`, `"all"`, `"noinline"`
        //
        // Default: `"declarations"`
        withScope(scope): { linters+: { settings+: { godot+: { scope: scope } } } },
      },
      godox: {
        // Transforms each element using the function f.
        mapKeywords(f): { linters+: { settings+: { godox+: { keywords: std.map(f, super.keywords) } } } },
        // Report any comments starting with one of these keywords. This is useful for TODO or FIXME comments that might be left in the code accidentally and should be resolved before merging.
        //
        // Default: `["TODO","BUG","FIXME"]`
        withKeywords(keywords): { linters+: { settings+: { godox+: { keywords: if std.isArray(v=keywords) then keywords else [keywords] } } } },
        // Report any comments starting with one of these keywords. This is useful for TODO or FIXME comments that might be left in the code accidentally and should be resolved before merging.
        //
        // Default: `["TODO","BUG","FIXME"]`
        //
        // **Note:** This function appends passed data to existing values
        withKeywordsMixin(keywords): { linters+: { settings+: { godox+: { keywords+: if std.isArray(v=keywords) then keywords else [keywords] } } } },
      },
      goheader: {
        values: {
          // Constants to use in the template.
          withConst(const): { linters+: { settings+: { goheader+: { values+: { const: const } } } } },
          // Constants to use in the template.
          //
          // **Note:** This function merges passed data with existing values
          withConstMixin(const): { linters+: { settings+: { goheader+: { values+: { const+: const } } } } },
          // Regular expressions to use in your template.
          withRegexp(regexp): { linters+: { settings+: { goheader+: { values+: { regexp: regexp } } } } },
          // Regular expressions to use in your template.
          //
          // **Note:** This function merges passed data with existing values
          withRegexpMixin(regexp): { linters+: { settings+: { goheader+: { values+: { regexp+: regexp } } } } },
        },
        // Template to put on top of every file.
        withTemplate(template): { linters+: { settings+: { goheader+: { template: template } } } },
        // Path to the file containing the template source.
        withTemplatePath(templatePath): { linters+: { settings+: { goheader+: { 'template-path': templatePath } } } },
        withValues(values): { linters+: { settings+: { goheader+: { values: values } } } },
        // **Note:** This function merges passed data with existing values
        withValuesMixin(values): { linters+: { settings+: { goheader+: { values+: values } } } },
      },
      gomoddirectives: {
        // Transforms each element using the function f.
        mapReplaceAllowList(f): { linters+: { settings+: { gomoddirectives+: { 'replace-allow-list': std.map(f, super['replace-allow-list']) } } } },
        // Check the validity of the module path.
        //
        // Default: `false`
        withCheckModulePath(checkModulePath): { linters+: { settings+: { gomoddirectives+: { 'check-module-path': checkModulePath } } } },
        // Forbid the use of the `exclude` directives.
        //
        // Default: `false`
        withExcludeForbidden(excludeForbidden): { linters+: { settings+: { gomoddirectives+: { 'exclude-forbidden': excludeForbidden } } } },
        // Forbid the use of the `godebug` directive.
        //
        // Default: `false`
        withGoDebugForbidden(goDebugForbidden): { linters+: { settings+: { gomoddirectives+: { 'go-debug-forbidden': goDebugForbidden } } } },
        // Defines a pattern to validate `go` minimum version directive.
        //
        // Default: `""`
        withGoVersionPattern(goVersionPattern): { linters+: { settings+: { gomoddirectives+: { 'go-version-pattern': goVersionPattern } } } },
        // Forbid the use of the `ignore` directives. (>= go1.25)
        //
        // Default: `false`
        withIgnoreForbidden(ignoreForbidden): { linters+: { settings+: { gomoddirectives+: { 'ignore-forbidden': ignoreForbidden } } } },
        // List of allowed `replace` directives.
        withReplaceAllowList(replaceAllowList): { linters+: { settings+: { gomoddirectives+: { 'replace-allow-list': if std.isArray(v=replaceAllowList) then replaceAllowList else [replaceAllowList] } } } },
        // List of allowed `replace` directives.
        //
        // **Note:** This function appends passed data to existing values
        withReplaceAllowListMixin(replaceAllowList): { linters+: { settings+: { gomoddirectives+: { 'replace-allow-list'+: if std.isArray(v=replaceAllowList) then replaceAllowList else [replaceAllowList] } } } },
        // Allow local `replace` directives.
        //
        // Default: `true`
        withReplaceLocal(replaceLocal): { linters+: { settings+: { gomoddirectives+: { 'replace-local': replaceLocal } } } },
        // Allow to not explain why the version has been retracted in the `retract` directives.
        //
        // Default: `false`
        withRetractAllowNoExplanation(retractAllowNoExplanation): { linters+: { settings+: { gomoddirectives+: { 'retract-allow-no-explanation': retractAllowNoExplanation } } } },
        // Forbid the use of the `tool` directives.
        //
        // Default: `false`
        withToolForbidden(toolForbidden): { linters+: { settings+: { gomoddirectives+: { 'tool-forbidden': toolForbidden } } } },
        // Forbid the use of the `toolchain` directive.
        //
        // Default: `false`
        withToolchainForbidden(toolchainForbidden): { linters+: { settings+: { gomoddirectives+: { 'toolchain-forbidden': toolchainForbidden } } } },
        // Defines a pattern to validate `toolchain` directive.
        withToolchainPattern(toolchainPattern): { linters+: { settings+: { gomoddirectives+: { 'toolchain-pattern': toolchainPattern } } } },
      },
      gomodguard: {
        allowed: {
          // Transforms each element using the function f.
          mapDomains(f): { linters+: { settings+: { gomodguard+: { allowed+: { domains: std.map(f, super.domains) } } } } },
          // Transforms each element using the function f.
          mapModules(f): { linters+: { settings+: { gomodguard+: { allowed+: { modules: std.map(f, super.modules) } } } } },
          // List of allowed module domains.
          withDomains(domains): { linters+: { settings+: { gomodguard+: { allowed+: { domains: if std.isArray(v=domains) then domains else [domains] } } } } },
          // List of allowed module domains.
          //
          // **Note:** This function appends passed data to existing values
          withDomainsMixin(domains): { linters+: { settings+: { gomodguard+: { allowed+: { domains+: if std.isArray(v=domains) then domains else [domains] } } } } },
          // List of allowed modules.
          withModules(modules): { linters+: { settings+: { gomodguard+: { allowed+: { modules: if std.isArray(v=modules) then modules else [modules] } } } } },
          // List of allowed modules.
          //
          // **Note:** This function appends passed data to existing values
          withModulesMixin(modules): { linters+: { settings+: { gomodguard+: { allowed+: { modules+: if std.isArray(v=modules) then modules else [modules] } } } } },
        },
        blocked: {
          // Transforms each element using the function f.
          mapModules(f): { linters+: { settings+: { gomodguard+: { blocked+: { modules: std.map(f, super.modules) } } } } },
          // Transforms each element using the function f.
          mapVersions(f): { linters+: { settings+: { gomodguard+: { blocked+: { versions: std.map(f, super.versions) } } } } },
          // Raise lint issues if loading local path with replace directive
          //
          // Default: `true`
          withLocalReplaceDirectives(localReplaceDirectives): { linters+: { settings+: { gomodguard+: { blocked+: { 'local-replace-directives': localReplaceDirectives } } } } },
          // List of blocked modules.
          withModules(modules): { linters+: { settings+: { gomodguard+: { blocked+: { modules: if std.isArray(v=modules) then modules else [modules] } } } } },
          // List of blocked modules.
          //
          // **Note:** This function appends passed data to existing values
          withModulesMixin(modules): { linters+: { settings+: { gomodguard+: { blocked+: { modules+: if std.isArray(v=modules) then modules else [modules] } } } } },
          // List of blocked module version constraints.
          withVersions(versions): { linters+: { settings+: { gomodguard+: { blocked+: { versions: if std.isArray(v=versions) then versions else [versions] } } } } },
          // List of blocked module version constraints.
          //
          // **Note:** This function appends passed data to existing values
          withVersionsMixin(versions): { linters+: { settings+: { gomodguard+: { blocked+: { versions+: if std.isArray(v=versions) then versions else [versions] } } } } },
        },
        withAllowed(allowed): { linters+: { settings+: { gomodguard+: { allowed: allowed } } } },
        // **Note:** This function merges passed data with existing values
        withAllowedMixin(allowed): { linters+: { settings+: { gomodguard+: { allowed+: allowed } } } },
        withBlocked(blocked): { linters+: { settings+: { gomodguard+: { blocked: blocked } } } },
        // **Note:** This function merges passed data with existing values
        withBlockedMixin(blocked): { linters+: { settings+: { gomodguard+: { blocked+: blocked } } } },
      },
      gomodguardV2: {
        // Helpers to construct a single item of `allowed`.
        allowed: {
          // Allowed values: `""`, `"exact"`, `"prefix"`, `"regex"`
          //
          // Default: `"exact"`
          withMatchType(matchType): { 'match-type': matchType },
          withModule(module): { module: module },
          withVersion(version): { version: version },
        },
        // Helpers to construct a single item of `blocked`.
        blocked: {
          // Transforms each element using the function f.
          mapRecommendations(f): { recommendations: std.map(f, super.recommendations) },
          withMatchType(matchType): { 'match-type': matchType },
          withModule(module): { module: module },
          withReason(reason): { reason: reason },
          withRecommendations(recommendations): { recommendations: if std.isArray(v=recommendations) then recommendations else [recommendations] },
          // **Note:** This function appends passed data to existing values
          withRecommendationsMixin(recommendations): { recommendations+: if std.isArray(v=recommendations) then recommendations else [recommendations] },
          withVersion(version): { version: version },
        },
        // Transforms each element using the function f.
        mapAllowed(f): { linters+: { settings+: { gomodguard_v2+: { allowed: std.map(f, super.allowed) } } } },
        // Transforms each element using the function f.
        mapBlocked(f): { linters+: { settings+: { gomodguard_v2+: { blocked: std.map(f, super.blocked) } } } },
        withAllowed(allowed): { linters+: { settings+: { gomodguard_v2+: { allowed: if std.isArray(v=allowed) then allowed else [allowed] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowedMixin(allowed): { linters+: { settings+: { gomodguard_v2+: { allowed+: if std.isArray(v=allowed) then allowed else [allowed] } } } },
        withBlocked(blocked): { linters+: { settings+: { gomodguard_v2+: { blocked: if std.isArray(v=blocked) then blocked else [blocked] } } } },
        // **Note:** This function appends passed data to existing values
        withBlockedMixin(blocked): { linters+: { settings+: { gomodguard_v2+: { blocked+: if std.isArray(v=blocked) then blocked else [blocked] } } } },
        withLocalReplaceDirectives(localReplaceDirectives): { linters+: { settings+: { gomodguard_v2+: { 'local-replace-directives': localReplaceDirectives } } } },
      },
      gosec: {
        // Transforms each element using the function f.
        mapExcludes(f): { linters+: { settings+: { gosec+: { excludes: std.map(f, super.excludes) } } } },
        // Transforms each element using the function f.
        mapIncludes(f): { linters+: { settings+: { gosec+: { includes: std.map(f, super.includes) } } } },
        // Concurrency value
        withConcurrency(concurrency): { linters+: { settings+: { gosec+: { concurrency: concurrency } } } },
        // Filter out the issues with a lower confidence than the given value
        //
        // Allowed values: `"low"`, `"medium"`, `"high"`
        //
        // Default: `"low"`
        withConfidence(confidence): { linters+: { settings+: { gosec+: { confidence: confidence } } } },
        // To specify the configuration of rules
        withConfig(config): { linters+: { settings+: { gosec+: { config: config } } } },
        // To specify the configuration of rules
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { linters+: { settings+: { gosec+: { config+: config } } } },
        // To specify a set of rules to explicitly exclude
        withExcludes(excludes): { linters+: { settings+: { gosec+: { excludes: if std.isArray(v=excludes) then excludes else [excludes] } } } },
        // To specify a set of rules to explicitly exclude
        //
        // **Note:** This function appends passed data to existing values
        withExcludesMixin(excludes): { linters+: { settings+: { gosec+: { excludes+: if std.isArray(v=excludes) then excludes else [excludes] } } } },
        // To select a subset of rules to run
        withIncludes(includes): { linters+: { settings+: { gosec+: { includes: if std.isArray(v=includes) then includes else [includes] } } } },
        // To select a subset of rules to run
        //
        // **Note:** This function appends passed data to existing values
        withIncludesMixin(includes): { linters+: { settings+: { gosec+: { includes+: if std.isArray(v=includes) then includes else [includes] } } } },
        // Filter out the issues with a lower severity than the given value
        //
        // Allowed values: `"low"`, `"medium"`, `"high"`
        //
        // Default: `"low"`
        withSeverity(severity): { linters+: { settings+: { gosec+: { severity: severity } } } },
      },
      gosmopolitan: {
        // Transforms each element using the function f.
        mapEscapeHatches(f): { linters+: { settings+: { gosmopolitan+: { 'escape-hatches': std.map(f, super['escape-hatches']) } } } },
        // Transforms each element using the function f.
        mapWatchForScripts(f): { linters+: { settings+: { gosmopolitan+: { 'watch-for-scripts': std.map(f, super['watch-for-scripts']) } } } },
        // Allow and ignore `time.Local` usages.
        //
        // Default: `false`
        withAllowTimeLocal(allowTimeLocal): { linters+: { settings+: { gosmopolitan+: { 'allow-time-local': allowTimeLocal } } } },
        // List of fully qualified names in the `full/pkg/path.name` form, to act as "i18n escape hatches".
        withEscapeHatches(escapeHatches): { linters+: { settings+: { gosmopolitan+: { 'escape-hatches': if std.isArray(v=escapeHatches) then escapeHatches else [escapeHatches] } } } },
        // List of fully qualified names in the `full/pkg/path.name` form, to act as "i18n escape hatches".
        //
        // **Note:** This function appends passed data to existing values
        withEscapeHatchesMixin(escapeHatches): { linters+: { settings+: { gosmopolitan+: { 'escape-hatches'+: if std.isArray(v=escapeHatches) then escapeHatches else [escapeHatches] } } } },
        // List of Unicode scripts to watch for any usage in string literals.
        withWatchForScripts(watchForScripts): { linters+: { settings+: { gosmopolitan+: { 'watch-for-scripts': if std.isArray(v=watchForScripts) then watchForScripts else [watchForScripts] } } } },
        // List of Unicode scripts to watch for any usage in string literals.
        //
        // **Note:** This function appends passed data to existing values
        withWatchForScriptsMixin(watchForScripts): { linters+: { settings+: { gosmopolitan+: { 'watch-for-scripts'+: if std.isArray(v=watchForScripts) then watchForScripts else [watchForScripts] } } } },
      },
      govet: {
        // Transforms each element using the function f.
        mapDisable(f): { linters+: { settings+: { govet+: { disable: std.map(f, super.disable) } } } },
        // Transforms each element using the function f.
        mapEnable(f): { linters+: { settings+: { govet+: { enable: std.map(f, super.enable) } } } },
        // Disable analyzers by name.
        withDisable(disable): { linters+: { settings+: { govet+: { disable: if std.isArray(v=disable) then disable else [disable] } } } },
        // Disable all analyzers.
        //
        // Default: `false`
        withDisableAll(disableAll): { linters+: { settings+: { govet+: { 'disable-all': disableAll } } } },
        // Disable analyzers by name.
        //
        // **Note:** This function appends passed data to existing values
        withDisableMixin(disable): { linters+: { settings+: { govet+: { disable+: if std.isArray(v=disable) then disable else [disable] } } } },
        // Enable analyzers by name.
        withEnable(enable): { linters+: { settings+: { govet+: { enable: if std.isArray(v=enable) then enable else [enable] } } } },
        // Enable all analyzers.
        //
        // Default: `false`
        withEnableAll(enableAll): { linters+: { settings+: { govet+: { 'enable-all': enableAll } } } },
        // Enable analyzers by name.
        //
        // **Note:** This function appends passed data to existing values
        withEnableMixin(enable): { linters+: { settings+: { govet+: { enable+: if std.isArray(v=enable) then enable else [enable] } } } },
        // Settings per analyzer. Map of analyzer name to specific settings.
        // Run `go tool vet help` to find out more.
        withSettings(settings): { linters+: { settings+: { govet+: { settings: settings } } } },
        // Settings per analyzer. Map of analyzer name to specific settings.
        // Run `go tool vet help` to find out more.
        //
        // **Note:** This function merges passed data with existing values
        withSettingsMixin(settings): { linters+: { settings+: { govet+: { settings+: settings } } } },
      },
      grouper: {
        // Default: `false`
        withConstRequireGrouping(constRequireGrouping): { linters+: { settings+: { grouper+: { 'const-require-grouping': constRequireGrouping } } } },
        // Default: `false`
        withConstRequireSingleConst(constRequireSingleConst): { linters+: { settings+: { grouper+: { 'const-require-single-const': constRequireSingleConst } } } },
        // Default: `false`
        withImportRequireGrouping(importRequireGrouping): { linters+: { settings+: { grouper+: { 'import-require-grouping': importRequireGrouping } } } },
        // Default: `false`
        withImportRequireSingleImport(importRequireSingleImport): { linters+: { settings+: { grouper+: { 'import-require-single-import': importRequireSingleImport } } } },
        // Default: `false`
        withTypeRequireGrouping(typeRequireGrouping): { linters+: { settings+: { grouper+: { 'type-require-grouping': typeRequireGrouping } } } },
        // Default: `false`
        withTypeRequireSingleType(typeRequireSingleType): { linters+: { settings+: { grouper+: { 'type-require-single-type': typeRequireSingleType } } } },
        // Default: `false`
        withVarRequireGrouping(varRequireGrouping): { linters+: { settings+: { grouper+: { 'var-require-grouping': varRequireGrouping } } } },
        // Default: `false`
        withVarRequireSingleVar(varRequireSingleVar): { linters+: { settings+: { grouper+: { 'var-require-single-var': varRequireSingleVar } } } },
      },
      iface: {
        // Transforms each element using the function f.
        mapEnable(f): { linters+: { settings+: { iface+: { enable: std.map(f, super.enable) } } } },
        settings: {
          unused: {
            // Transforms each element using the function f.
            mapExclude(f): { linters+: { settings+: { iface+: { settings+: { unused+: { exclude: std.map(f, super.exclude) } } } } } },
            withExclude(exclude): { linters+: { settings+: { iface+: { settings+: { unused+: { exclude: if std.isArray(v=exclude) then exclude else [exclude] } } } } } },
            // **Note:** This function appends passed data to existing values
            withExcludeMixin(exclude): { linters+: { settings+: { iface+: { settings+: { unused+: { exclude+: if std.isArray(v=exclude) then exclude else [exclude] } } } } } },
          },
          withUnused(unused): { linters+: { settings+: { iface+: { settings+: { unused: unused } } } } },
          // **Note:** This function merges passed data with existing values
          withUnusedMixin(unused): { linters+: { settings+: { iface+: { settings+: { unused+: unused } } } } },
        },
        // Enable analyzers by name.
        withEnable(enable): { linters+: { settings+: { iface+: { enable: if std.isArray(v=enable) then enable else [enable] } } } },
        // Enable analyzers by name.
        //
        // **Note:** This function appends passed data to existing values
        withEnableMixin(enable): { linters+: { settings+: { iface+: { enable+: if std.isArray(v=enable) then enable else [enable] } } } },
        withSettings(settings): { linters+: { settings+: { iface+: { settings: settings } } } },
        // **Note:** This function merges passed data with existing values
        withSettingsMixin(settings): { linters+: { settings+: { iface+: { settings+: settings } } } },
      },
      importas: {
        // Helpers to construct a single item of `alias`.
        //
        // List of aliases
        alias: {
          // Package alias e.g. autoscalingv1alpha1
          withAlias(alias): { alias: alias },
          // Package path e.g. knative.dev/serving/pkg/apis/autoscaling/v1alpha1
          withPkg(pkg): { pkg: pkg },
        },
        // Transforms each element using the function f.
        mapAlias(f): { linters+: { settings+: { importas+: { alias: std.map(f, super.alias) } } } },
        // List of aliases
        withAlias(alias): { linters+: { settings+: { importas+: { alias: if std.isArray(v=alias) then alias else [alias] } } } },
        // List of aliases
        //
        // **Note:** This function appends passed data to existing values
        withAliasMixin(alias): { linters+: { settings+: { importas+: { alias+: if std.isArray(v=alias) then alias else [alias] } } } },
        // Do not allow non-required aliases.
        //
        // Default: `false`
        withNoExtraAliases(noExtraAliases): { linters+: { settings+: { importas+: { 'no-extra-aliases': noExtraAliases } } } },
        // Do not allow unaliased imports of aliased packages.
        //
        // Default: `false`
        withNoUnaliased(noUnaliased): { linters+: { settings+: { importas+: { 'no-unaliased': noUnaliased } } } },
      },
      inamedparam: {
        // Skips check for interface methods with only a single parameter.
        //
        // Default: `false`
        withSkipSingleParam(skipSingleParam): { linters+: { settings+: { inamedparam+: { 'skip-single-param': skipSingleParam } } } },
      },
      ineffassign: {
        // Check escaping variables of type error, may cause false positives.
        //
        // Default: `false`
        withCheckEscapingErrors(checkEscapingErrors): { linters+: { settings+: { ineffassign+: { 'check-escaping-errors': checkEscapingErrors } } } },
      },
      interfacebloat: {
        // The maximum number of methods allowed for an interface.
        withMax(max): { linters+: { settings+: { interfacebloat+: { max: max } } } },
      },
      iotamixing: {
        // Whether to report individual consts rather than just the const block.
        //
        // Default: `false`
        withReportIndividual(reportIndividual): { linters+: { settings+: { iotamixing+: { 'report-individual': reportIndividual } } } },
      },
      // Use either `reject` or `allow` properties for interfaces matching.
      ireturn: {
        // Transforms each element using the function f.
        mapAllow(f): { linters+: { settings+: { ireturn+: { allow: std.map(f, super.allow) } } } },
        // Transforms each element using the function f.
        mapReject(f): { linters+: { settings+: { ireturn+: { reject: std.map(f, super.reject) } } } },
        withAllow(allow): { linters+: { settings+: { ireturn+: { allow: if std.isArray(v=allow) then allow else [allow] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowMixin(allow): { linters+: { settings+: { ireturn+: { allow+: if std.isArray(v=allow) then allow else [allow] } } } },
        withReject(reject): { linters+: { settings+: { ireturn+: { reject: if std.isArray(v=reject) then reject else [reject] } } } },
        // **Note:** This function appends passed data to existing values
        withRejectMixin(reject): { linters+: { settings+: { ireturn+: { reject+: if std.isArray(v=reject) then reject else [reject] } } } },
      },
      lll: {
        // Maximum allowed line length, lines longer will be reported.
        //
        // Default: `120`
        withLineLength(lineLength): { linters+: { settings+: { lll+: { 'line-length': lineLength } } } },
        // Width of "\t" in spaces.
        //
        // Default: `1`
        withTabWidth(tabWidth): { linters+: { settings+: { lll+: { 'tab-width': tabWidth } } } },
      },
      loggercheck: {
        // Transforms each element using the function f.
        mapRules(f): { linters+: { settings+: { loggercheck+: { rules: std.map(f, super.rules) } } } },
        // Allow check for the github.com/go-kit/log library.
        //
        // Default: `true`
        withKitlog(kitlog): { linters+: { settings+: { loggercheck+: { kitlog: kitlog } } } },
        // Allow check for the k8s.io/klog/v2 library.
        //
        // Default: `true`
        withKlog(klog): { linters+: { settings+: { loggercheck+: { klog: klog } } } },
        // Allow check for the github.com/go-logr/logr library.
        //
        // Default: `true`
        withLogr(logr): { linters+: { settings+: { loggercheck+: { logr: logr } } } },
        // Require printf-like format specifier (%s, %d for example) not present.
        //
        // Default: `false`
        withNoPrintfLike(noPrintfLike): { linters+: { settings+: { loggercheck+: { 'no-printf-like': noPrintfLike } } } },
        // Require all logging keys to be inlined constant strings.
        //
        // Default: `false`
        withRequireStringKey(requireStringKey): { linters+: { settings+: { loggercheck+: { 'require-string-key': requireStringKey } } } },
        // List of custom rules to check against, where each rule is a single logger pattern, useful for wrapped loggers.
        withRules(rules): { linters+: { settings+: { loggercheck+: { rules: if std.isArray(v=rules) then rules else [rules] } } } },
        // List of custom rules to check against, where each rule is a single logger pattern, useful for wrapped loggers.
        //
        // **Note:** This function appends passed data to existing values
        withRulesMixin(rules): { linters+: { settings+: { loggercheck+: { rules+: if std.isArray(v=rules) then rules else [rules] } } } },
        // Allow check for the log/slog library.
        //
        // Default: `true`
        withSlog(slog): { linters+: { settings+: { loggercheck+: { slog: slog } } } },
        // Allow check for the "sugar logger" from go.uber.org/zap library.
        //
        // Default: `true`
        withZap(zap): { linters+: { settings+: { loggercheck+: { zap: zap } } } },
      },
      // Maintainability index https://docs.microsoft.com/en-us/visualstudio/code-quality/code-metrics-maintainability-index-range-and-meaning?view=vs-2022
      maintidx: {
        // Minimum accatpable maintainability index level (see https://docs.microsoft.com/en-us/visualstudio/code-quality/code-metrics-maintainability-index-range-and-meaning?view=vs-2022)
        //
        // Default: `20`
        withUnder(under): { linters+: { settings+: { maintidx+: { under: under } } } },
      },
      makezero: {
        // Allow only slices initialized with a length of zero.
        //
        // Default: `false`
        withAlways(always): { linters+: { settings+: { makezero+: { always: always } } } },
      },
      // Correct spellings using locale preferences for US or UK. Default is to use a neutral variety of English.
      misspell: {
        // Helpers to construct a single item of `extra-words`.
        //
        // Extra word corrections.
        extraWords: {
          withCorrection(correction): { correction: correction },
          withTypo(typo): { typo: typo },
        },
        // Transforms each element using the function f.
        mapExtraWords(f): { linters+: { settings+: { misspell+: { 'extra-words': std.map(f, super['extra-words']) } } } },
        // Transforms each element using the function f.
        mapIgnoreRules(f): { linters+: { settings+: { misspell+: { 'ignore-rules': std.map(f, super['ignore-rules']) } } } },
        // Extra word corrections.
        withExtraWords(extraWords): { linters+: { settings+: { misspell+: { 'extra-words': if std.isArray(v=extraWords) then extraWords else [extraWords] } } } },
        // Extra word corrections.
        //
        // **Note:** This function appends passed data to existing values
        withExtraWordsMixin(extraWords): { linters+: { settings+: { misspell+: { 'extra-words'+: if std.isArray(v=extraWords) then extraWords else [extraWords] } } } },
        // List of rules to ignore.
        withIgnoreRules(ignoreRules): { linters+: { settings+: { misspell+: { 'ignore-rules': if std.isArray(v=ignoreRules) then ignoreRules else [ignoreRules] } } } },
        // List of rules to ignore.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreRulesMixin(ignoreRules): { linters+: { settings+: { misspell+: { 'ignore-rules'+: if std.isArray(v=ignoreRules) then ignoreRules else [ignoreRules] } } } },
        // Allowed values: `"US"`, `"UK"`
        withLocale(locale): { linters+: { settings+: { misspell+: { locale: locale } } } },
        // Mode of the analysis.
        //
        // Allowed values: `"restricted"`, `""`, `"default"`
        //
        // Default: `""`
        withMode(mode): { linters+: { settings+: { misspell+: { mode: mode } } } },
      },
      mnd: {
        // Transforms each element using the function f.
        mapChecks(f): { linters+: { settings+: { mnd+: { checks: std.map(f, super.checks) } } } },
        // Transforms each element using the function f.
        mapIgnoredFiles(f): { linters+: { settings+: { mnd+: { 'ignored-files': std.map(f, super['ignored-files']) } } } },
        // Transforms each element using the function f.
        mapIgnoredFunctions(f): { linters+: { settings+: { mnd+: { 'ignored-functions': std.map(f, super['ignored-functions']) } } } },
        // Transforms each element using the function f.
        mapIgnoredNumbers(f): { linters+: { settings+: { mnd+: { 'ignored-numbers': std.map(f, super['ignored-numbers']) } } } },
        // The list of enabled checks, see https://github.com/tommy-muehle/go-mnd/#checks for description.
        withChecks(checks): { linters+: { settings+: { mnd+: { checks: if std.isArray(v=checks) then checks else [checks] } } } },
        // The list of enabled checks, see https://github.com/tommy-muehle/go-mnd/#checks for description.
        //
        // **Note:** This function appends passed data to existing values
        withChecksMixin(checks): { linters+: { settings+: { mnd+: { checks+: if std.isArray(v=checks) then checks else [checks] } } } },
        // List of file patterns to exclude from analysis.
        withIgnoredFiles(ignoredFiles): { linters+: { settings+: { mnd+: { 'ignored-files': if std.isArray(v=ignoredFiles) then ignoredFiles else [ignoredFiles] } } } },
        // List of file patterns to exclude from analysis.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoredFilesMixin(ignoredFiles): { linters+: { settings+: { mnd+: { 'ignored-files'+: if std.isArray(v=ignoredFiles) then ignoredFiles else [ignoredFiles] } } } },
        // Comma-separated list of function patterns to exclude from the analysis.
        withIgnoredFunctions(ignoredFunctions): { linters+: { settings+: { mnd+: { 'ignored-functions': if std.isArray(v=ignoredFunctions) then ignoredFunctions else [ignoredFunctions] } } } },
        // Comma-separated list of function patterns to exclude from the analysis.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoredFunctionsMixin(ignoredFunctions): { linters+: { settings+: { mnd+: { 'ignored-functions'+: if std.isArray(v=ignoredFunctions) then ignoredFunctions else [ignoredFunctions] } } } },
        // List of numbers to exclude from analysis.
        withIgnoredNumbers(ignoredNumbers): { linters+: { settings+: { mnd+: { 'ignored-numbers': if std.isArray(v=ignoredNumbers) then ignoredNumbers else [ignoredNumbers] } } } },
        // List of numbers to exclude from analysis.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoredNumbersMixin(ignoredNumbers): { linters+: { settings+: { mnd+: { 'ignored-numbers'+: if std.isArray(v=ignoredNumbers) then ignoredNumbers else [ignoredNumbers] } } } },
      },
      modernize: {
        // Transforms each element using the function f.
        mapDisable(f): { linters+: { settings+: { modernize+: { disable: std.map(f, super.disable) } } } },
        // List of analyzers to disable.
        withDisable(disable): { linters+: { settings+: { modernize+: { disable: if std.isArray(v=disable) then disable else [disable] } } } },
        // List of analyzers to disable.
        //
        // **Note:** This function appends passed data to existing values
        withDisableMixin(disable): { linters+: { settings+: { modernize+: { disable+: if std.isArray(v=disable) then disable else [disable] } } } },
      },
      musttag: {
        // Helpers to construct a single item of `functions`.
        functions: {
          withArgPos(argPos): { 'arg-pos': argPos },
          withName(name): { name: name },
          withTag(tag): { tag: tag },
        },
        // Transforms each element using the function f.
        mapFunctions(f): { linters+: { settings+: { musttag+: { functions: std.map(f, super.functions) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapFunctionsByName(name, transformFunc): { linters+: { settings+: { musttag+: { functions: [if c.name == name then transformFunc(c) else c for c in super.functions] } } } },
        withFunctions(functions): { linters+: { settings+: { musttag+: { functions: if std.isArray(v=functions) then functions else [functions] } } } },
        // **Note:** This function appends passed data to existing values
        withFunctionsMixin(functions): { linters+: { settings+: { musttag+: { functions+: if std.isArray(v=functions) then functions else [functions] } } } },
      },
      nakedret: {
        // Report if a function has more lines of code than this value and it has naked returns.
        //
        // Default: `30`
        withMaxFuncLines(maxFuncLines): { linters+: { settings+: { nakedret+: { 'max-func-lines': maxFuncLines } } } },
      },
      nestif: {
        // Minimum complexity of "if" statements to report.
        //
        // Default: `5`
        withMinComplexity(minComplexity): { linters+: { settings+: { nestif+: { 'min-complexity': minComplexity } } } },
      },
      nilnil: {
        // Transforms each element using the function f.
        mapCheckedTypes(f): { linters+: { settings+: { nilnil+: { 'checked-types': std.map(f, super['checked-types']) } } } },
        // List of return types to check.
        //
        // Default: `["chan","func","iface","map","ptr","uintptr","unsafeptr"]`
        withCheckedTypes(checkedTypes): { linters+: { settings+: { nilnil+: { 'checked-types': if std.isArray(v=checkedTypes) then checkedTypes else [checkedTypes] } } } },
        // List of return types to check.
        //
        // Default: `["chan","func","iface","map","ptr","uintptr","unsafeptr"]`
        //
        // **Note:** This function appends passed data to existing values
        withCheckedTypesMixin(checkedTypes): { linters+: { settings+: { nilnil+: { 'checked-types'+: if std.isArray(v=checkedTypes) then checkedTypes else [checkedTypes] } } } },
        // In addition, detect opposite situation (simultaneous return of non-nil error and valid value).
        //
        // Default: `false`
        withDetectOpposite(detectOpposite): { linters+: { settings+: { nilnil+: { 'detect-opposite': detectOpposite } } } },
        // To check functions with only two return values.
        //
        // Default: `true`
        withOnlyTwo(onlyTwo): { linters+: { settings+: { nilnil+: { 'only-two': onlyTwo } } } },
      },
      nlreturn: {
        // set block size that is still ok
        //
        // Default: `0`
        withBlockSize(blockSize): { linters+: { settings+: { nlreturn+: { 'block-size': blockSize } } } },
      },
      nolintlint: {
        // Transforms each element using the function f.
        mapAllowNoExplanation(f): { linters+: { settings+: { nolintlint+: { 'allow-no-explanation': std.map(f, super['allow-no-explanation']) } } } },
        // Exclude these linters from requiring an explanation.
        //
        // Default: `[]`
        withAllowNoExplanation(allowNoExplanation): { linters+: { settings+: { nolintlint+: { 'allow-no-explanation': if std.isArray(v=allowNoExplanation) then allowNoExplanation else [allowNoExplanation] } } } },
        // Exclude these linters from requiring an explanation.
        //
        // Default: `[]`
        //
        // **Note:** This function appends passed data to existing values
        withAllowNoExplanationMixin(allowNoExplanation): { linters+: { settings+: { nolintlint+: { 'allow-no-explanation'+: if std.isArray(v=allowNoExplanation) then allowNoExplanation else [allowNoExplanation] } } } },
        // Enable to ensure that nolint directives are all used.
        //
        // Default: `true`
        withAllowUnused(allowUnused): { linters+: { settings+: { nolintlint+: { 'allow-unused': allowUnused } } } },
        // Enable to require an explanation of nonzero length after each nolint directive.
        //
        // Default: `false`
        withRequireExplanation(requireExplanation): { linters+: { settings+: { nolintlint+: { 'require-explanation': requireExplanation } } } },
        // Enable to require nolint directives to mention the specific linter being suppressed.
        //
        // Default: `false`
        withRequireSpecific(requireSpecific): { linters+: { settings+: { nolintlint+: { 'require-specific': requireSpecific } } } },
      },
      nonamedreturns: {
        // Report named error if it is assigned inside defer.
        //
        // Default: `false`
        withReportErrorInDefer(reportErrorInDefer): { linters+: { settings+: { nonamedreturns+: { 'report-error-in-defer': reportErrorInDefer } } } },
      },
      paralleltest: {
        // Check that defer is not used with t.Parallel (use t.Cleanup instead).
        //
        // Default: `false`
        withCheckCleanup(checkCleanup): { linters+: { settings+: { paralleltest+: { 'check-cleanup': checkCleanup } } } },
        // Ignore missing calls to `t.Parallel()` and only report incorrect uses of it.
        //
        // Default: `false`
        withIgnoreMissing(ignoreMissing): { linters+: { settings+: { paralleltest+: { 'ignore-missing': ignoreMissing } } } },
        // Ignore missing calls to `t.Parallel()` in subtests. Top-level tests are still required to have `t.Parallel`, but subtests are allowed to skip it.
        //
        // Default: `false`
        withIgnoreMissingSubtests(ignoreMissingSubtests): { linters+: { settings+: { paralleltest+: { 'ignore-missing-subtests': ignoreMissingSubtests } } } },
      },
      perfsprint: {
        // Enable/disable optimization of bool formatting.
        //
        // Default: `true`
        withBoolFormat(boolFormat): { linters+: { settings+: { perfsprint+: { 'bool-format': boolFormat } } } },
        // Enable/disable optimization of concat loop.
        //
        // Default: `true`
        withConcatLoop(concatLoop): { linters+: { settings+: { perfsprint+: { 'concat-loop': concatLoop } } } },
        // Optimizes into `err.Error()` even if it is only equivalent for non-nil errors.
        //
        // Default: `false`
        withErrError(errError): { linters+: { settings+: { perfsprint+: { 'err-error': errError } } } },
        // Enable/disable optimization of error formatting.
        //
        // Default: `true`
        withErrorFormat(errorFormat): { linters+: { settings+: { perfsprint+: { 'error-format': errorFormat } } } },
        // Optimizes `fmt.Errorf`.
        //
        // Default: `true`
        withErrorf(errorf): { linters+: { settings+: { perfsprint+: { errorf: errorf } } } },
        // Enable/disable optimization of hex formatting.
        //
        // Default: `true`
        withHexFormat(hexFormat): { linters+: { settings+: { perfsprint+: { 'hex-format': hexFormat } } } },
        // Optimizes even if it requires an int or uint type cast.
        //
        // Default: `true`
        withIntConversion(intConversion): { linters+: { settings+: { perfsprint+: { 'int-conversion': intConversion } } } },
        // Enable/disable optimization of integer formatting.
        //
        // Default: `true`
        withIntegerFormat(integerFormat): { linters+: { settings+: { perfsprint+: { 'integer-format': integerFormat } } } },
        // Optimization of `concat-loop` even with other operations.
        //
        // Default: `false`
        withLoopOtherOps(loopOtherOps): { linters+: { settings+: { perfsprint+: { 'loop-other-ops': loopOtherOps } } } },
        // Optimizes `fmt.Sprintf` with only one argument.
        //
        // Default: `true`
        withSprintf1(sprintf1): { linters+: { settings+: { perfsprint+: { sprintf1: sprintf1 } } } },
        // Optimizes into strings concatenation.
        //
        // Default: `true`
        withStrconcat(strconcat): { linters+: { settings+: { perfsprint+: { strconcat: strconcat } } } },
        // Enable/disable optimization of string formatting.
        //
        // Default: `true`
        withStringFormat(stringFormat): { linters+: { settings+: { perfsprint+: { 'string-format': stringFormat } } } },
      },
      // We do not recommend using this linter before doing performance profiling.
      // For most programs usage of `prealloc` will be premature optimization.
      prealloc: {
        // Report preallocation suggestions on for loops.
        //
        // Default: `false`
        withForLoops(forLoops): { linters+: { settings+: { prealloc+: { 'for-loops': forLoops } } } },
        // Report preallocation suggestions on range loops.
        //
        // Default: `true`
        withRangeLoops(rangeLoops): { linters+: { settings+: { prealloc+: { 'range-loops': rangeLoops } } } },
        // Report preallocation suggestions only on simple loops that have no returns/breaks/continues/gotos in them.
        //
        // Default: `true`
        withSimple(simple): { linters+: { settings+: { prealloc+: { simple: simple } } } },
      },
      predeclared: {
        // Transforms each element using the function f.
        mapIgnore(f): { linters+: { settings+: { predeclared+: { ignore: std.map(f, super.ignore) } } } },
        // List of predeclared identifiers to not report on.
        withIgnore(ignore): { linters+: { settings+: { predeclared+: { ignore: if std.isArray(v=ignore) then ignore else [ignore] } } } },
        // List of predeclared identifiers to not report on.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreMixin(ignore): { linters+: { settings+: { predeclared+: { ignore+: if std.isArray(v=ignore) then ignore else [ignore] } } } },
        // Include method names and field names in checks.
        //
        // Default: `false`
        withQualifiedName(qualifiedName): { linters+: { settings+: { predeclared+: { 'qualified-name': qualifiedName } } } },
      },
      promlinter: {
        // Transforms each element using the function f.
        mapDisabledLinters(f): { linters+: { settings+: { promlinter+: { 'disabled-linters': std.map(f, super['disabled-linters']) } } } },
        withDisabledLinters(disabledLinters): { linters+: { settings+: { promlinter+: { 'disabled-linters': if std.isArray(v=disabledLinters) then disabledLinters else [disabledLinters] } } } },
        // **Note:** This function appends passed data to existing values
        withDisabledLintersMixin(disabledLinters): { linters+: { settings+: { promlinter+: { 'disabled-linters'+: if std.isArray(v=disabledLinters) then disabledLinters else [disabledLinters] } } } },
        withStrict(strict): { linters+: { settings+: { promlinter+: { strict: strict } } } },
      },
      protogetter: {
        // Transforms each element using the function f.
        mapSkipFiles(f): { linters+: { settings+: { protogetter+: { 'skip-files': std.map(f, super['skip-files']) } } } },
        // Transforms each element using the function f.
        mapSkipGeneratedBy(f): { linters+: { settings+: { protogetter+: { 'skip-generated-by': std.map(f, super['skip-generated-by']) } } } },
        // Skip first argument of append function.
        //
        // Default: `false`
        withReplaceFirstArgInAppend(replaceFirstArgInAppend): { linters+: { settings+: { protogetter+: { 'replace-first-arg-in-append': replaceFirstArgInAppend } } } },
        // Skip any generated files from the checking.
        //
        // Default: `false`
        withSkipAnyGenerated(skipAnyGenerated): { linters+: { settings+: { protogetter+: { 'skip-any-generated': skipAnyGenerated } } } },
        withSkipFiles(skipFiles): { linters+: { settings+: { protogetter+: { 'skip-files': if std.isArray(v=skipFiles) then skipFiles else [skipFiles] } } } },
        // **Note:** This function appends passed data to existing values
        withSkipFilesMixin(skipFiles): { linters+: { settings+: { protogetter+: { 'skip-files'+: if std.isArray(v=skipFiles) then skipFiles else [skipFiles] } } } },
        withSkipGeneratedBy(skipGeneratedBy): { linters+: { settings+: { protogetter+: { 'skip-generated-by': if std.isArray(v=skipGeneratedBy) then skipGeneratedBy else [skipGeneratedBy] } } } },
        // **Note:** This function appends passed data to existing values
        withSkipGeneratedByMixin(skipGeneratedBy): { linters+: { settings+: { protogetter+: { 'skip-generated-by'+: if std.isArray(v=skipGeneratedBy) then skipGeneratedBy else [skipGeneratedBy] } } } },
      },
      reassign: {
        // Transforms each element using the function f.
        mapPatterns(f): { linters+: { settings+: { reassign+: { patterns: std.map(f, super.patterns) } } } },
        withPatterns(patterns): { linters+: { settings+: { reassign+: { patterns: if std.isArray(v=patterns) then patterns else [patterns] } } } },
        // **Note:** This function appends passed data to existing values
        withPatternsMixin(patterns): { linters+: { settings+: { reassign+: { patterns+: if std.isArray(v=patterns) then patterns else [patterns] } } } },
      },
      recvcheck: {
        // Transforms each element using the function f.
        mapExclusions(f): { linters+: { settings+: { recvcheck+: { exclusions: std.map(f, super.exclusions) } } } },
        // Disables the built-in method exclusions.
        //
        // Default: `true`
        withDisableBuiltin(disableBuiltin): { linters+: { settings+: { recvcheck+: { 'disable-builtin': disableBuiltin } } } },
        // User-defined method exclusions.
        withExclusions(exclusions): { linters+: { settings+: { recvcheck+: { exclusions: if std.isArray(v=exclusions) then exclusions else [exclusions] } } } },
        // User-defined method exclusions.
        //
        // **Note:** This function appends passed data to existing values
        withExclusionsMixin(exclusions): { linters+: { settings+: { recvcheck+: { exclusions+: if std.isArray(v=exclusions) then exclusions else [exclusions] } } } },
      },
      revive: {
        // Helpers to construct a single item of `directives`.
        directives: {
          // Transforms each element using the function f.
          mapArguments(f): { arguments: std.map(f, super.arguments) },
          // Transforms each element using the function f.
          mapExclude(f): { exclude: std.map(f, super.exclude) },
          withArguments(arguments): { arguments: if std.isArray(v=arguments) then arguments else [arguments] },
          // **Note:** This function appends passed data to existing values
          withArgumentsMixin(arguments): { arguments+: if std.isArray(v=arguments) then arguments else [arguments] },
          withExclude(exclude): { exclude: if std.isArray(v=exclude) then exclude else [exclude] },
          // **Note:** This function appends passed data to existing values
          withExcludeMixin(exclude): { exclude+: if std.isArray(v=exclude) then exclude else [exclude] },
          // Allowed values: `"specify-disable-reason"`
          withName(name): { name: name },
          // Allowed values: `"warning"`, `"error"`
          withSeverity(severity): { severity: severity },
        },
        // Transforms each element using the function f.
        mapDirectives(f): { linters+: { settings+: { revive+: { directives: std.map(f, super.directives) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapDirectivesByName(name, transformFunc): { linters+: { settings+: { revive+: { directives: [if c.name == name then transformFunc(c) else c for c in super.directives] } } } },
        // Transforms each element using the function f.
        mapRules(f): { linters+: { settings+: { revive+: { rules: std.map(f, super.rules) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapRulesByName(name, transformFunc): { linters+: { settings+: { revive+: { rules: [if c.name == name then transformFunc(c) else c for c in super.rules] } } } },
        // Helpers to construct a single item of `rules`.
        rules: {
          // Transforms each element using the function f.
          mapArguments(f): { arguments: std.map(f, super.arguments) },
          // Transforms each element using the function f.
          mapExclude(f): { exclude: std.map(f, super.exclude) },
          withArguments(arguments): { arguments: if std.isArray(v=arguments) then arguments else [arguments] },
          // **Note:** This function appends passed data to existing values
          withArgumentsMixin(arguments): { arguments+: if std.isArray(v=arguments) then arguments else [arguments] },
          withDisabled(disabled): { disabled: disabled },
          withExclude(exclude): { exclude: if std.isArray(v=exclude) then exclude else [exclude] },
          // **Note:** This function appends passed data to existing values
          withExcludeMixin(exclude): { exclude+: if std.isArray(v=exclude) then exclude else [exclude] },
          // Allowed values: `"add-constant"`, `"argument-limit"`, `"atomic"`, `"banned-characters"`, `"bare-return"`, `"blank-imports"`, `"bool-literal-in-expr"`, `"call-to-gc"`, `"cognitive-complexity"`, `"comment-spacings"`, `"comments-density"`, `"confusing-naming"`, `"confusing-results"`, `"constant-logical-expr"`, `"context-as-argument"`, `"context-keys-type"`, `"cyclomatic"`, `"datarace"`, `"deep-exit"`, `"defer"`, `"dot-imports"`, `"duplicated-imports"`, `"early-return"`, `"empty-block"`, `"empty-lines"`, `"enforce-map-style"`, `"enforce-repeated-arg-type-style"`, `"enforce-slice-style"`, `"enforce-switch-style"`, `"epoch-naming"`, `"error-naming"`, `"error-return"`, `"error-strings"`, `"errorf"`, `"exported"`, `"file-header"`, `"file-length-limit"`, `"filename-format"`, `"flag-parameter"`, `"forbidden-call-in-wg-go"`, `"function-length"`, `"function-result-limit"`, `"get-return"`, `"identical-branches"`, `"identical-ifelseif-branches"`, `"identical-ifelseif-conditions"`, `"identical-switch-branches"`, `"identical-switch-conditions"`, `"if-return"`, `"import-alias-naming"`, `"import-shadowing"`, `"imports-blocklist"`, `"increment-decrement"`, `"indent-error-flow"`, `"inefficient-map-lookup"`, `"line-length-limit"`, `"max-control-nesting"`, `"max-public-structs"`, `"modifies-parameter"`, `"modifies-value-receiver"`, `"nested-structs"`, `"optimize-operands-order"`, `"package-comments"`, `"package-naming"`, `"package-directory-mismatch"`, `"range-val-address"`, `"range-val-in-closure"`, `"range"`, `"receiver-naming"`, `"redefines-builtin-id"`, `"redundant-build-tag"`, `"redundant-import-alias"`, `"redundant-test-main-exit"`, `"string-format"`, `"string-of-int"`, `"struct-tag"`, `"superfluous-else"`, `"time-date"`, `"time-equal"`, `"time-naming"`, `"unchecked-type-assertion"`, `"unconditional-recursion"`, `"unexported-naming"`, `"unexported-return"`, `"unhandled-error"`, `"unnecessary-format"`, `"unnecessary-if"`, `"unnecessary-stmt"`, `"unreachable-code"`, `"unsecure-url-scheme"`, `"unused-parameter"`, `"unused-receiver"`, `"use-any"`, `"use-errors-new"`, `"use-fmt-print"`, `"use-slices-sort"`, `"use-waitgroup-go"`, `"useless-break"`, `"useless-fallthrough"`, `"var-declaration"`, `"var-naming"`, `"waitgroup-by-value"`
          withName(name): { name: name },
          // Allowed values: `"warning"`, `"error"`
          withSeverity(severity): { severity: severity },
        },
        withConfidence(confidence): { linters+: { settings+: { revive+: { confidence: confidence } } } },
        withDirectives(directives): { linters+: { settings+: { revive+: { directives: if std.isArray(v=directives) then directives else [directives] } } } },
        // **Note:** This function appends passed data to existing values
        withDirectivesMixin(directives): { linters+: { settings+: { revive+: { directives+: if std.isArray(v=directives) then directives else [directives] } } } },
        // Default: `false`
        withEnableAllRules(enableAllRules): { linters+: { settings+: { revive+: { 'enable-all-rules': enableAllRules } } } },
        // Default: `false`
        withEnableDefaultRules(enableDefaultRules): { linters+: { settings+: { revive+: { 'enable-default-rules': enableDefaultRules } } } },
        withMaxOpenFiles(maxOpenFiles): { linters+: { settings+: { revive+: { 'max-open-files': maxOpenFiles } } } },
        withRules(rules): { linters+: { settings+: { revive+: { rules: if std.isArray(v=rules) then rules else [rules] } } } },
        // **Note:** This function appends passed data to existing values
        withRulesMixin(rules): { linters+: { settings+: { revive+: { rules+: if std.isArray(v=rules) then rules else [rules] } } } },
        // Allowed values: `"warning"`, `"error"`
        withSeverity(severity): { linters+: { settings+: { revive+: { severity: severity } } } },
      },
      rowserrcheck: {
        // Transforms each element using the function f.
        mapPackages(f): { linters+: { settings+: { rowserrcheck+: { packages: std.map(f, super.packages) } } } },
        withPackages(packages): { linters+: { settings+: { rowserrcheck+: { packages: if std.isArray(v=packages) then packages else [packages] } } } },
        // **Note:** This function appends passed data to existing values
        withPackagesMixin(packages): { linters+: { settings+: { rowserrcheck+: { packages+: if std.isArray(v=packages) then packages else [packages] } } } },
      },
      sloglint: {
        // Helpers to construct a single item of `custom-funcs`.
        //
        // Analyze custom functions in addition to the standard log/slog functions.
        customFuncs: {
          // The position of the "args ...any" argument in the function signature, starting from 0. If there are no arguments in the function, a negative value must be passed.
          withArgsPos(argsPos): { 'args-pos': argsPos },
          // The position of the "msg string" argument in the function signature, starting from 0. If there is no message in the function, a negative value must be passed.
          withMsgPos(msgPos): { 'msg-pos': msgPos },
          // The full name of the function, including the package. If the function is a method, the receiver type must be wrapped in parentheses.
          withName(name): { name: name },
        },
        // Transforms each element using the function f.
        mapAllowedKeys(f): { linters+: { settings+: { sloglint+: { 'allowed-keys': std.map(f, super['allowed-keys']) } } } },
        // Transforms each element using the function f.
        mapCustomFuncs(f): { linters+: { settings+: { sloglint+: { 'custom-funcs': std.map(f, super['custom-funcs']) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapCustomFuncsByName(name, transformFunc): { linters+: { settings+: { sloglint+: { 'custom-funcs': [if c.name == name then transformFunc(c) else c for c in super['custom-funcs']] } } } },
        // Transforms each element using the function f.
        mapForbiddenKeys(f): { linters+: { settings+: { sloglint+: { 'forbidden-keys': std.map(f, super['forbidden-keys']) } } } },
        // Report the use of log keys that are not explicitly allowed.
        withAllowedKeys(allowedKeys): { linters+: { settings+: { sloglint+: { 'allowed-keys': if std.isArray(v=allowedKeys) then allowedKeys else [allowedKeys] } } } },
        // Report the use of log keys that are not explicitly allowed.
        //
        // **Note:** This function appends passed data to existing values
        withAllowedKeysMixin(allowedKeys): { linters+: { settings+: { sloglint+: { 'allowed-keys'+: if std.isArray(v=allowedKeys) then allowedKeys else [allowedKeys] } } } },
        // Report two or more arguments on the same line.
        //
        // Default: `false`
        withArgsOnSepLines(argsOnSepLines): { linters+: { settings+: { sloglint+: { 'args-on-sep-lines': argsOnSepLines } } } },
        // Report any use of key-value pairs as function call arguments.
        //
        // Default: `false`
        withAttrOnly(attrOnly): { linters+: { settings+: { sloglint+: { 'attr-only': attrOnly } } } },
        // Report the use of functions without a context.Context.
        //
        // Allowed values: `""`, `"all"`, `"scope"`
        //
        // Default: `""`
        withContext(context): { linters+: { settings+: { sloglint+: { context: context } } } },
        // Analyze custom functions in addition to the standard log/slog functions.
        withCustomFuncs(customFuncs): { linters+: { settings+: { sloglint+: { 'custom-funcs': if std.isArray(v=customFuncs) then customFuncs else [customFuncs] } } } },
        // Analyze custom functions in addition to the standard log/slog functions.
        //
        // **Note:** This function appends passed data to existing values
        withCustomFuncsMixin(customFuncs): { linters+: { settings+: { sloglint+: { 'custom-funcs'+: if std.isArray(v=customFuncs) then customFuncs else [customFuncs] } } } },
        // Report the use of forbidden log keys.
        withForbiddenKeys(forbiddenKeys): { linters+: { settings+: { sloglint+: { 'forbidden-keys': if std.isArray(v=forbiddenKeys) then forbiddenKeys else [forbiddenKeys] } } } },
        // Report the use of forbidden log keys.
        //
        // **Note:** This function appends passed data to existing values
        withForbiddenKeysMixin(forbiddenKeys): { linters+: { settings+: { sloglint+: { 'forbidden-keys'+: if std.isArray(v=forbiddenKeys) then forbiddenKeys else [forbiddenKeys] } } } },
        // Report log keys that do not match a particular naming case.
        //
        // Allowed values: `"snake"`, `"kebab"`, `"camel"`, `"pascal"`
        withKeyNamingCase(keyNamingCase): { linters+: { settings+: { sloglint+: { 'key-naming-case': keyNamingCase } } } },
        // Report any use of attributes as function call arguments.
        //
        // Default: `false`
        withKvOnly(kvOnly): { linters+: { settings+: { sloglint+: { 'kv-only': kvOnly } } } },
        // Report log messages that do not match a particular style.
        //
        // Allowed values: `""`, `"lowercased"`, `"capitalized"`
        //
        // Default: `""`
        withMsgStyle(msgStyle): { linters+: { settings+: { sloglint+: { 'msg-style': msgStyle } } } },
        // Report the use of global loggers.
        //
        // Allowed values: `""`, `"all"`, `"default"`
        //
        // Default: `""`
        withNoGlobal(noGlobal): { linters+: { settings+: { sloglint+: { 'no-global': noGlobal } } } },
        // Report the use of both key-value pairs and attributes within a single function call.
        //
        // Default: `true`
        withNoMixedArgs(noMixedArgs): { linters+: { settings+: { sloglint+: { 'no-mixed-args': noMixedArgs } } } },
        // Report the use of string literals as log keys.
        //
        // Default: `false`
        withNoRawKeys(noRawKeys): { linters+: { settings+: { sloglint+: { 'no-raw-keys': noRawKeys } } } },
        // Report dynamic log messages, such as those that are built with fmt.Sprintf.
        //
        // Default: `false`
        withStaticMsg(staticMsg): { linters+: { settings+: { sloglint+: { 'static-msg': staticMsg } } } },
      },
      spancheck: {
        // Transforms each element using the function f.
        mapChecks(f): { linters+: { settings+: { spancheck+: { checks: std.map(f, super.checks) } } } },
        // Transforms each element using the function f.
        mapExtraStartSpanSignatures(f): { linters+: { settings+: { spancheck+: { 'extra-start-span-signatures': std.map(f, super['extra-start-span-signatures']) } } } },
        // Transforms each element using the function f.
        mapIgnoreCheckSignatures(f): { linters+: { settings+: { spancheck+: { 'ignore-check-signatures': std.map(f, super['ignore-check-signatures']) } } } },
        // Checks to enable.
        withChecks(checks): { linters+: { settings+: { spancheck+: { checks: if std.isArray(v=checks) then checks else [checks] } } } },
        // Checks to enable.
        //
        // **Note:** This function appends passed data to existing values
        withChecksMixin(checks): { linters+: { settings+: { spancheck+: { checks+: if std.isArray(v=checks) then checks else [checks] } } } },
        // A list of regexes for additional function signatures that create spans.
        withExtraStartSpanSignatures(extraStartSpanSignatures): { linters+: { settings+: { spancheck+: { 'extra-start-span-signatures': if std.isArray(v=extraStartSpanSignatures) then extraStartSpanSignatures else [extraStartSpanSignatures] } } } },
        // A list of regexes for additional function signatures that create spans.
        //
        // **Note:** This function appends passed data to existing values
        withExtraStartSpanSignaturesMixin(extraStartSpanSignatures): { linters+: { settings+: { spancheck+: { 'extra-start-span-signatures'+: if std.isArray(v=extraStartSpanSignatures) then extraStartSpanSignatures else [extraStartSpanSignatures] } } } },
        // A list of regexes for function signatures that silence `record-error` and `set-status` reports if found in the call path to a returned error.
        withIgnoreCheckSignatures(ignoreCheckSignatures): { linters+: { settings+: { spancheck+: { 'ignore-check-signatures': if std.isArray(v=ignoreCheckSignatures) then ignoreCheckSignatures else [ignoreCheckSignatures] } } } },
        // A list of regexes for function signatures that silence `record-error` and `set-status` reports if found in the call path to a returned error.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreCheckSignaturesMixin(ignoreCheckSignatures): { linters+: { settings+: { spancheck+: { 'ignore-check-signatures'+: if std.isArray(v=ignoreCheckSignatures) then ignoreCheckSignatures else [ignoreCheckSignatures] } } } },
      },
      staticcheck: {
        // Transforms each element using the function f.
        mapChecks(f): { linters+: { settings+: { staticcheck+: { checks: std.map(f, super.checks) } } } },
        // Transforms each element using the function f.
        mapDotImportWhitelist(f): { linters+: { settings+: { staticcheck+: { 'dot-import-whitelist': std.map(f, super['dot-import-whitelist']) } } } },
        // Transforms each element using the function f.
        mapHttpStatusCodeWhitelist(f): { linters+: { settings+: { staticcheck+: { 'http-status-code-whitelist': std.map(f, super['http-status-code-whitelist']) } } } },
        // Transforms each element using the function f.
        mapInitialisms(f): { linters+: { settings+: { staticcheck+: { initialisms: std.map(f, super.initialisms) } } } },
        withChecks(checks): { linters+: { settings+: { staticcheck+: { checks: if std.isArray(v=checks) then checks else [checks] } } } },
        // **Note:** This function appends passed data to existing values
        withChecksMixin(checks): { linters+: { settings+: { staticcheck+: { checks+: if std.isArray(v=checks) then checks else [checks] } } } },
        // By default, ST1001 forbids all uses of dot imports in non-test packages. This setting allows setting a whitelist of import paths that can be dot-imported anywhere.
        withDotImportWhitelist(dotImportWhitelist): { linters+: { settings+: { staticcheck+: { 'dot-import-whitelist': if std.isArray(v=dotImportWhitelist) then dotImportWhitelist else [dotImportWhitelist] } } } },
        // By default, ST1001 forbids all uses of dot imports in non-test packages. This setting allows setting a whitelist of import paths that can be dot-imported anywhere.
        //
        // **Note:** This function appends passed data to existing values
        withDotImportWhitelistMixin(dotImportWhitelist): { linters+: { settings+: { staticcheck+: { 'dot-import-whitelist'+: if std.isArray(v=dotImportWhitelist) then dotImportWhitelist else [dotImportWhitelist] } } } },
        // ST1013 recommends using constants from the net/http package instead of hard-coding numeric HTTP status codes. This setting specifies a list of numeric status codes that this check does not complain about.
        //
        // Default: `["200","400","404","500"]`
        withHttpStatusCodeWhitelist(httpStatusCodeWhitelist): { linters+: { settings+: { staticcheck+: { 'http-status-code-whitelist': if std.isArray(v=httpStatusCodeWhitelist) then httpStatusCodeWhitelist else [httpStatusCodeWhitelist] } } } },
        // ST1013 recommends using constants from the net/http package instead of hard-coding numeric HTTP status codes. This setting specifies a list of numeric status codes that this check does not complain about.
        //
        // Default: `["200","400","404","500"]`
        //
        // **Note:** This function appends passed data to existing values
        withHttpStatusCodeWhitelistMixin(httpStatusCodeWhitelist): { linters+: { settings+: { staticcheck+: { 'http-status-code-whitelist'+: if std.isArray(v=httpStatusCodeWhitelist) then httpStatusCodeWhitelist else [httpStatusCodeWhitelist] } } } },
        // ST1003 check, among other things, for the correct capitalization of initialisms. The set of known initialisms can be configured with this option.
        withInitialisms(initialisms): { linters+: { settings+: { staticcheck+: { initialisms: if std.isArray(v=initialisms) then initialisms else [initialisms] } } } },
        // ST1003 check, among other things, for the correct capitalization of initialisms. The set of known initialisms can be configured with this option.
        //
        // **Note:** This function appends passed data to existing values
        withInitialismsMixin(initialisms): { linters+: { settings+: { staticcheck+: { initialisms+: if std.isArray(v=initialisms) then initialisms else [initialisms] } } } },
      },
      tagalign: {
        // Transforms each element using the function f.
        mapOrder(f): { linters+: { settings+: { tagalign+: { order: std.map(f, super.order) } } } },
        // Align and sort can be used together or separately.
        //
        // Default: `true`
        withAlign(align): { linters+: { settings+: { tagalign+: { align: align } } } },
        // Specify the order of tags, the other tags will be sorted by name.
        //
        // Default: `[]`
        withOrder(order): { linters+: { settings+: { tagalign+: { order: if std.isArray(v=order) then order else [order] } } } },
        // Specify the order of tags, the other tags will be sorted by name.
        //
        // Default: `[]`
        //
        // **Note:** This function appends passed data to existing values
        withOrderMixin(order): { linters+: { settings+: { tagalign+: { order+: if std.isArray(v=order) then order else [order] } } } },
        // Whether enable tags sort.
        //
        // Default: `true`
        withSort(sort): { linters+: { settings+: { tagalign+: { sort: sort } } } },
        // Whether enable strict style.
        //
        // Default: `false`
        withStrict(strict): { linters+: { settings+: { tagalign+: { strict: strict } } } },
      },
      tagliatelle: {
        case: {
          // Transforms each element using the function f.
          mapIgnoredFields(f): { linters+: { settings+: { tagliatelle+: { case+: { 'ignored-fields': std.map(f, super['ignored-fields']) } } } } },
          // Transforms each element using the function f.
          mapOverrides(f): { linters+: { settings+: { tagliatelle+: { case+: { overrides: std.map(f, super.overrides) } } } } },
          // Helpers to construct a single item of `overrides`.
          //
          // Overrides the default/root configuration.
          overrides: {
            // Transforms each element using the function f.
            mapIgnoredFields(f): { 'ignored-fields': std.map(f, super['ignored-fields']) },
            // Defines the association between tag name and case.
            withExtendedRules(extendedRules): { 'extended-rules': extendedRules },
            // Defines the association between tag name and case.
            //
            // **Note:** This function merges passed data with existing values
            withExtendedRulesMixin(extendedRules): { 'extended-rules'+: extendedRules },
            // Ignore the package (takes precedence over all other configurations).
            //
            // Default: `false`
            withIgnore(ignore): { ignore: ignore },
            // The field names to ignore.
            withIgnoredFields(ignoredFields): { 'ignored-fields': if std.isArray(v=ignoredFields) then ignoredFields else [ignoredFields] },
            // The field names to ignore.
            //
            // **Note:** This function appends passed data to existing values
            withIgnoredFieldsMixin(ignoredFields): { 'ignored-fields'+: if std.isArray(v=ignoredFields) then ignoredFields else [ignoredFields] },
            // A package path.
            withPkg(pkg): { pkg: pkg },
            withRules(rules): { rules: rules },
            // **Note:** This function merges passed data with existing values
            withRulesMixin(rules): { rules+: rules },
            // Use the struct field name to check the name of the struct tag.
            //
            // Default: `false`
            withUseFieldName(useFieldName): { 'use-field-name': useFieldName },
          },
          // Defines the association between tag name and case.
          withExtendedRules(extendedRules): { linters+: { settings+: { tagliatelle+: { case+: { 'extended-rules': extendedRules } } } } },
          // Defines the association between tag name and case.
          //
          // **Note:** This function merges passed data with existing values
          withExtendedRulesMixin(extendedRules): { linters+: { settings+: { tagliatelle+: { case+: { 'extended-rules'+: extendedRules } } } } },
          // The field names to ignore.
          withIgnoredFields(ignoredFields): { linters+: { settings+: { tagliatelle+: { case+: { 'ignored-fields': if std.isArray(v=ignoredFields) then ignoredFields else [ignoredFields] } } } } },
          // The field names to ignore.
          //
          // **Note:** This function appends passed data to existing values
          withIgnoredFieldsMixin(ignoredFields): { linters+: { settings+: { tagliatelle+: { case+: { 'ignored-fields'+: if std.isArray(v=ignoredFields) then ignoredFields else [ignoredFields] } } } } },
          // Overrides the default/root configuration.
          withOverrides(overrides): { linters+: { settings+: { tagliatelle+: { case+: { overrides: if std.isArray(v=overrides) then overrides else [overrides] } } } } },
          // Overrides the default/root configuration.
          //
          // **Note:** This function appends passed data to existing values
          withOverridesMixin(overrides): { linters+: { settings+: { tagliatelle+: { case+: { overrides+: if std.isArray(v=overrides) then overrides else [overrides] } } } } },
          withRules(rules): { linters+: { settings+: { tagliatelle+: { case+: { rules: rules } } } } },
          // **Note:** This function merges passed data with existing values
          withRulesMixin(rules): { linters+: { settings+: { tagliatelle+: { case+: { rules+: rules } } } } },
          // Use the struct field name to check the name of the struct tag.
          //
          // Default: `false`
          withUseFieldName(useFieldName): { linters+: { settings+: { tagliatelle+: { case+: { 'use-field-name': useFieldName } } } } },
        },
        withCase(case): { linters+: { settings+: { tagliatelle+: { case: case } } } },
        // **Note:** This function merges passed data with existing values
        withCaseMixin(case): { linters+: { settings+: { tagliatelle+: { case+: case } } } },
      },
      testifylint: {
        boolCompare: {
          // To ignore user defined types (over builtin bool).
          //
          // Default: `false`
          withIgnoreCustomTypes(ignoreCustomTypes): { linters+: { settings+: { testifylint+: { 'bool-compare'+: { 'ignore-custom-types': ignoreCustomTypes } } } } },
        },
        expectedActual: {
          // Regexp for expected variable name.
          //
          // Default: `"(^(exp(ected)?|want(ed)?)([A-Z]\\w*)?$)|(^(\\w*[a-z])?(Exp(ected)?|Want(ed)?)$)"`
          withPattern(pattern): { linters+: { settings+: { testifylint+: { 'expected-actual'+: { pattern: pattern } } } } },
        },
        formatter: {
          // To enable go vet's printf checks.
          //
          // Default: `true`
          withCheckFormatString(checkFormatString): { linters+: { settings+: { testifylint+: { formatter+: { 'check-format-string': checkFormatString } } } } },
          // To require f-assertions (e.g. assert.Equalf) if format string is used, even if there are no variable-length variables.
          //
          // Default: `false`
          withRequireFFuncs(requireFFuncs): { linters+: { settings+: { testifylint+: { formatter+: { 'require-f-funcs': requireFFuncs } } } } },
          // To require that the first element of msgAndArgs (msg) has a string type.
          //
          // Default: `true`
          withRequireStringMsg(requireStringMsg): { linters+: { settings+: { testifylint+: { formatter+: { 'require-string-msg': requireStringMsg } } } } },
        },
        goRequire: {
          // To ignore HTTP handlers (like http.HandlerFunc).
          //
          // Default: `false`
          withIgnoreHttpHandlers(ignoreHttpHandlers): { linters+: { settings+: { testifylint+: { 'go-require'+: { 'ignore-http-handlers': ignoreHttpHandlers } } } } },
        },
        // Transforms each element using the function f.
        mapDisable(f): { linters+: { settings+: { testifylint+: { disable: std.map(f, super.disable) } } } },
        // Transforms each element using the function f.
        mapEnable(f): { linters+: { settings+: { testifylint+: { enable: std.map(f, super.enable) } } } },
        requireError: {
          // Regexp for assertions to analyze. If defined, then only matched error assertions will be reported.
          //
          // Default: `""`
          withFnPattern(fnPattern): { linters+: { settings+: { testifylint+: { 'require-error'+: { 'fn-pattern': fnPattern } } } } },
        },
        suiteExtraAssertCall: {
          // To require or remove extra Assert() call?
          //
          // Allowed values: `"remove"`, `"require"`
          //
          // Default: `"remove"`
          withMode(mode): { linters+: { settings+: { testifylint+: { 'suite-extra-assert-call'+: { mode: mode } } } } },
        },
        withBoolCompare(boolCompare): { linters+: { settings+: { testifylint+: { 'bool-compare': boolCompare } } } },
        // **Note:** This function merges passed data with existing values
        withBoolCompareMixin(boolCompare): { linters+: { settings+: { testifylint+: { 'bool-compare'+: boolCompare } } } },
        // Disable specific checkers.
        withDisable(disable): { linters+: { settings+: { testifylint+: { disable: if std.isArray(v=disable) then disable else [disable] } } } },
        // Disable all checkers.
        //
        // Default: `false`
        withDisableAll(disableAll): { linters+: { settings+: { testifylint+: { 'disable-all': disableAll } } } },
        // Disable specific checkers.
        //
        // **Note:** This function appends passed data to existing values
        withDisableMixin(disable): { linters+: { settings+: { testifylint+: { disable+: if std.isArray(v=disable) then disable else [disable] } } } },
        // Enable specific checkers.
        //
        // Default: `["blank-import","bool-compare","compares","contains","empty","encoded-compare","equal-values","error-is-as","error-nil",...`
        withEnable(enable): { linters+: { settings+: { testifylint+: { enable: if std.isArray(v=enable) then enable else [enable] } } } },
        // Enable all checkers.
        //
        // Default: `false`
        withEnableAll(enableAll): { linters+: { settings+: { testifylint+: { 'enable-all': enableAll } } } },
        // Enable specific checkers.
        //
        // Default: `["blank-import","bool-compare","compares","contains","empty","encoded-compare","equal-values","error-is-as","error-nil",...`
        //
        // **Note:** This function appends passed data to existing values
        withEnableMixin(enable): { linters+: { settings+: { testifylint+: { enable+: if std.isArray(v=enable) then enable else [enable] } } } },
        withExpectedActual(expectedActual): { linters+: { settings+: { testifylint+: { 'expected-actual': expectedActual } } } },
        // **Note:** This function merges passed data with existing values
        withExpectedActualMixin(expectedActual): { linters+: { settings+: { testifylint+: { 'expected-actual'+: expectedActual } } } },
        withFormatter(formatter): { linters+: { settings+: { testifylint+: { formatter: formatter } } } },
        // **Note:** This function merges passed data with existing values
        withFormatterMixin(formatter): { linters+: { settings+: { testifylint+: { formatter+: formatter } } } },
        withGoRequire(goRequire): { linters+: { settings+: { testifylint+: { 'go-require': goRequire } } } },
        // **Note:** This function merges passed data with existing values
        withGoRequireMixin(goRequire): { linters+: { settings+: { testifylint+: { 'go-require'+: goRequire } } } },
        withRequireError(requireError): { linters+: { settings+: { testifylint+: { 'require-error': requireError } } } },
        // **Note:** This function merges passed data with existing values
        withRequireErrorMixin(requireError): { linters+: { settings+: { testifylint+: { 'require-error'+: requireError } } } },
        withSuiteExtraAssertCall(suiteExtraAssertCall): { linters+: { settings+: { testifylint+: { 'suite-extra-assert-call': suiteExtraAssertCall } } } },
        // **Note:** This function merges passed data with existing values
        withSuiteExtraAssertCallMixin(suiteExtraAssertCall): { linters+: { settings+: { testifylint+: { 'suite-extra-assert-call'+: suiteExtraAssertCall } } } },
      },
      testpackage: {
        // Transforms each element using the function f.
        mapAllowPackages(f): { linters+: { settings+: { testpackage+: { 'allow-packages': std.map(f, super['allow-packages']) } } } },
        // List of packages that don't end with _test that tests are allowed to be in.
        withAllowPackages(allowPackages): { linters+: { settings+: { testpackage+: { 'allow-packages': if std.isArray(v=allowPackages) then allowPackages else [allowPackages] } } } },
        // List of packages that don't end with _test that tests are allowed to be in.
        //
        // **Note:** This function appends passed data to existing values
        withAllowPackagesMixin(allowPackages): { linters+: { settings+: { testpackage+: { 'allow-packages'+: if std.isArray(v=allowPackages) then allowPackages else [allowPackages] } } } },
        // Files with names matching this regular expression are skipped.
        withSkipRegexp(skipRegexp): { linters+: { settings+: { testpackage+: { 'skip-regexp': skipRegexp } } } },
      },
      thelper: {
        benchmark: {
          // Check if `b.Helper()` begins helper function.
          //
          // Default: `true`
          withBegin(begin): { linters+: { settings+: { thelper+: { benchmark+: { begin: begin } } } } },
          // Check if *testing.B is first param of helper function.
          //
          // Default: `true`
          withFirst(first): { linters+: { settings+: { thelper+: { benchmark+: { first: first } } } } },
          // Check if *testing.B param has b name.
          //
          // Default: `true`
          withName(name): { linters+: { settings+: { thelper+: { benchmark+: { name: name } } } } },
        },
        fuzz: {
          // Check if `f.Helper()` begins helper function.
          //
          // Default: `true`
          withBegin(begin): { linters+: { settings+: { thelper+: { fuzz+: { begin: begin } } } } },
          // Check if *testing.F is first param of helper function.
          //
          // Default: `true`
          withFirst(first): { linters+: { settings+: { thelper+: { fuzz+: { first: first } } } } },
          // Check if *testing.F param has f name.
          //
          // Default: `true`
          withName(name): { linters+: { settings+: { thelper+: { fuzz+: { name: name } } } } },
        },
        tb: {
          // Check if `tb.Helper()` begins helper function.
          //
          // Default: `true`
          withBegin(begin): { linters+: { settings+: { thelper+: { tb+: { begin: begin } } } } },
          // Check if *testing.TB is first param of helper function.
          //
          // Default: `true`
          withFirst(first): { linters+: { settings+: { thelper+: { tb+: { first: first } } } } },
          // Check if *testing.TB param has tb name.
          //
          // Default: `true`
          withName(name): { linters+: { settings+: { thelper+: { tb+: { name: name } } } } },
        },
        test: {
          // Check if `t.Helper()` begins helper function.
          //
          // Default: `true`
          withBegin(begin): { linters+: { settings+: { thelper+: { test+: { begin: begin } } } } },
          // Check if *testing.T is first param of helper function.
          //
          // Default: `true`
          withFirst(first): { linters+: { settings+: { thelper+: { test+: { first: first } } } } },
          // Check if *testing.T param has t name.
          //
          // Default: `true`
          withName(name): { linters+: { settings+: { thelper+: { test+: { name: name } } } } },
        },
        withBenchmark(benchmark): { linters+: { settings+: { thelper+: { benchmark: benchmark } } } },
        // **Note:** This function merges passed data with existing values
        withBenchmarkMixin(benchmark): { linters+: { settings+: { thelper+: { benchmark+: benchmark } } } },
        withFuzz(fuzz): { linters+: { settings+: { thelper+: { fuzz: fuzz } } } },
        // **Note:** This function merges passed data with existing values
        withFuzzMixin(fuzz): { linters+: { settings+: { thelper+: { fuzz+: fuzz } } } },
        withTb(tb): { linters+: { settings+: { thelper+: { tb: tb } } } },
        // **Note:** This function merges passed data with existing values
        withTbMixin(tb): { linters+: { settings+: { thelper+: { tb+: tb } } } },
        withTest(test): { linters+: { settings+: { thelper+: { test: test } } } },
        // **Note:** This function merges passed data with existing values
        withTestMixin(test): { linters+: { settings+: { thelper+: { test+: test } } } },
      },
      unconvert: {
        // Default: `false`
        withFastMath(fastMath): { linters+: { settings+: { unconvert+: { 'fast-math': fastMath } } } },
        // Default: `false`
        withSafe(safe): { linters+: { settings+: { unconvert+: { safe: safe } } } },
      },
      unparam: {
        // Inspect exported functions. Set to true if no external program/library imports your code.
        //
        // WARNING: if you enable this setting, unparam will report a lot of false-positives in text editors:
        // if it's called for subdir of a project it can't find external interfaces. All text editor integrations
        // with golangci-lint call it on a directory with the changed file.
        //
        // Default: `false`
        withCheckExported(checkExported): { linters+: { settings+: { unparam+: { 'check-exported': checkExported } } } },
      },
      unqueryvet: {
        // Helpers to construct a single item of `custom-rules`.
        customRules: {
          // Transforms each element using the function f.
          mapPatterns(f): { patterns: std.map(f, super.patterns) },
          withAction(action): { action: action },
          withId(id): { id: id },
          withMessage(message): { message: message },
          withPattern(pattern): { pattern: pattern },
          withPatterns(patterns): { patterns: if std.isArray(v=patterns) then patterns else [patterns] },
          // **Note:** This function appends passed data to existing values
          withPatternsMixin(patterns): { patterns+: if std.isArray(v=patterns) then patterns else [patterns] },
          withWhen(when): { when: when },
        },
        // Transforms each element using the function f.
        mapAllow(f): { linters+: { settings+: { unqueryvet+: { allow: std.map(f, super.allow) } } } },
        // Transforms each element using the function f.
        mapAllowedPatterns(f): { linters+: { settings+: { unqueryvet+: { 'allowed-patterns': std.map(f, super['allowed-patterns']) } } } },
        // Transforms each element using the function f.
        mapCustomRules(f): { linters+: { settings+: { unqueryvet+: { 'custom-rules': std.map(f, super['custom-rules']) } } } },
        // Transforms each element using the function f.
        mapIgnoredFunctions(f): { linters+: { settings+: { unqueryvet+: { 'ignored-functions': std.map(f, super['ignored-functions']) } } } },
        sqlBuilders: {
          // Default: `true`
          withBun(bun): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { bun: bun } } } } },
          // Default: `true`
          withEnt(ent): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { ent: ent } } } } },
          // Default: `true`
          withGorm(gorm): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { gorm: gorm } } } } },
          // Default: `true`
          withJet(jet): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { jet: jet } } } } },
          // Default: `true`
          withPgx(pgx): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { pgx: pgx } } } } },
          // Default: `true`
          withSqlboiler(sqlboiler): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { sqlboiler: sqlboiler } } } } },
          // Default: `true`
          withSqlx(sqlx): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { sqlx: sqlx } } } } },
          // Default: `true`
          withSquirrel(squirrel): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: { squirrel: squirrel } } } } },
        },
        // Allow is a list of SQL patterns to allow (whitelist).
        withAllow(allow): { linters+: { settings+: { unqueryvet+: { allow: if std.isArray(v=allow) then allow else [allow] } } } },
        // Allow is a list of SQL patterns to allow (whitelist).
        //
        // **Note:** This function appends passed data to existing values
        withAllowMixin(allow): { linters+: { settings+: { unqueryvet+: { allow+: if std.isArray(v=allow) then allow else [allow] } } } },
        // Regex patterns for acceptable SELECT * usage.
        withAllowedPatterns(allowedPatterns): { linters+: { settings+: { unqueryvet+: { 'allowed-patterns': if std.isArray(v=allowedPatterns) then allowedPatterns else [allowedPatterns] } } } },
        // Regex patterns for acceptable SELECT * usage.
        //
        // **Note:** This function appends passed data to existing values
        withAllowedPatternsMixin(allowedPatterns): { linters+: { settings+: { unqueryvet+: { 'allowed-patterns'+: if std.isArray(v=allowedPatterns) then allowedPatterns else [allowedPatterns] } } } },
        // Enable aliased wildcard detection like SELECT t.*.
        //
        // Default: `true`
        withCheckAliasedWildcard(checkAliasedWildcard): { linters+: { settings+: { unqueryvet+: { 'check-aliased-wildcard': checkAliasedWildcard } } } },
        // Enable format string analysis like fmt.Sprintf.
        //
        // Default: `true`
        withCheckFormatStrings(checkFormatStrings): { linters+: { settings+: { unqueryvet+: { 'check-format-strings': checkFormatStrings } } } },
        // Default: `false`
        withCheckN1(checkN1): { linters+: { settings+: { unqueryvet+: { 'check-n1': checkN1 } } } },
        // Enable SQL builder checking.
        //
        // Default: `true`
        withCheckSqlBuilders(checkSqlBuilders): { linters+: { settings+: { unqueryvet+: { 'check-sql-builders': checkSqlBuilders } } } },
        // Default: `false`
        withCheckSqlInjection(checkSqlInjection): { linters+: { settings+: { unqueryvet+: { 'check-sql-injection': checkSqlInjection } } } },
        // Enable strings.Builder analysis.
        //
        // Default: `true`
        withCheckStringBuilder(checkStringBuilder): { linters+: { settings+: { unqueryvet+: { 'check-string-builder': checkStringBuilder } } } },
        // Enable string concatenation analysis.
        //
        // Default: `true`
        withCheckStringConcat(checkStringConcat): { linters+: { settings+: { unqueryvet+: { 'check-string-concat': checkStringConcat } } } },
        // Enable subquery analysis.
        //
        // Default: `true`
        withCheckSubqueries(checkSubqueries): { linters+: { settings+: { unqueryvet+: { 'check-subqueries': checkSubqueries } } } },
        // Default: `false`
        withCheckTxLeaks(checkTxLeaks): { linters+: { settings+: { unqueryvet+: { 'check-tx-leaks': checkTxLeaks } } } },
        withCustomRules(customRules): { linters+: { settings+: { unqueryvet+: { 'custom-rules': if std.isArray(v=customRules) then customRules else [customRules] } } } },
        // **Note:** This function appends passed data to existing values
        withCustomRulesMixin(customRules): { linters+: { settings+: { unqueryvet+: { 'custom-rules'+: if std.isArray(v=customRules) then customRules else [customRules] } } } },
        // Functions to ignore.
        withIgnoredFunctions(ignoredFunctions): { linters+: { settings+: { unqueryvet+: { 'ignored-functions': if std.isArray(v=ignoredFunctions) then ignoredFunctions else [ignoredFunctions] } } } },
        // Functions to ignore.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoredFunctionsMixin(ignoredFunctions): { linters+: { settings+: { unqueryvet+: { 'ignored-functions'+: if std.isArray(v=ignoredFunctions) then ignoredFunctions else [ignoredFunctions] } } } },
        withSqlBuilders(sqlBuilders): { linters+: { settings+: { unqueryvet+: { 'sql-builders': sqlBuilders } } } },
        // **Note:** This function merges passed data with existing values
        withSqlBuildersMixin(sqlBuilders): { linters+: { settings+: { unqueryvet+: { 'sql-builders'+: sqlBuilders } } } },
      },
      unused: {
        // Default: `true`
        withExportedFieldsAreUsed(exportedFieldsAreUsed): { linters+: { settings+: { unused+: { 'exported-fields-are-used': exportedFieldsAreUsed } } } },
        // Default: `true`
        withFieldWritesAreUses(fieldWritesAreUses): { linters+: { settings+: { unused+: { 'field-writes-are-uses': fieldWritesAreUses } } } },
        // Default: `true`
        withGeneratedIsUsed(generatedIsUsed): { linters+: { settings+: { unused+: { 'generated-is-used': generatedIsUsed } } } },
        // Default: `true`
        withLocalVariablesAreUsed(localVariablesAreUsed): { linters+: { settings+: { unused+: { 'local-variables-are-used': localVariablesAreUsed } } } },
        // Default: `true`
        withParametersAreUsed(parametersAreUsed): { linters+: { settings+: { unused+: { 'parameters-are-used': parametersAreUsed } } } },
        // Default: `false`
        withPostStatementsAreReads(postStatementsAreReads): { linters+: { settings+: { unused+: { 'post-statements-are-reads': postStatementsAreReads } } } },
      },
      usestdlibvars: {
        // Suggest the use of constant.Kind.String().
        //
        // Default: `false`
        withConstantKind(constantKind): { linters+: { settings+: { usestdlibvars+: { 'constant-kind': constantKind } } } },
        // Suggest the use of crypto.Hash.String().
        //
        // Default: `false`
        withCryptoHash(cryptoHash): { linters+: { settings+: { usestdlibvars+: { 'crypto-hash': cryptoHash } } } },
        // Suggest the use of rpc.DefaultXXPath.
        //
        // Default: `false`
        withDefaultRpcPath(defaultRpcPath): { linters+: { settings+: { usestdlibvars+: { 'default-rpc-path': defaultRpcPath } } } },
        // Suggest the use of http.MethodXX.
        //
        // Default: `true`
        withHttpMethod(httpMethod): { linters+: { settings+: { usestdlibvars+: { 'http-method': httpMethod } } } },
        // Suggest the use of http.StatusXX.
        //
        // Default: `true`
        withHttpStatusCode(httpStatusCode): { linters+: { settings+: { usestdlibvars+: { 'http-status-code': httpStatusCode } } } },
        // Suggest the use of sql.LevelXX.String().
        //
        // Default: `false`
        withSqlIsolationLevel(sqlIsolationLevel): { linters+: { settings+: { usestdlibvars+: { 'sql-isolation-level': sqlIsolationLevel } } } },
        // Suggest the use of time.Month in time.Date.
        //
        // Default: `false`
        withTimeDateMonth(timeDateMonth): { linters+: { settings+: { usestdlibvars+: { 'time-date-month': timeDateMonth } } } },
        // Suggest the use of time.Layout.
        //
        // Default: `false`
        withTimeLayout(timeLayout): { linters+: { settings+: { usestdlibvars+: { 'time-layout': timeLayout } } } },
        // Suggest the use of time.Month.String().
        //
        // Default: `false`
        withTimeMonth(timeMonth): { linters+: { settings+: { usestdlibvars+: { 'time-month': timeMonth } } } },
        // Suggest the use of time.Weekday.String().
        //
        // Default: `false`
        withTimeWeekday(timeWeekday): { linters+: { settings+: { usestdlibvars+: { 'time-weekday': timeWeekday } } } },
        // Suggest the use of tls.SignatureScheme.String().
        //
        // Default: `false`
        withTlsSignatureScheme(tlsSignatureScheme): { linters+: { settings+: { usestdlibvars+: { 'tls-signature-scheme': tlsSignatureScheme } } } },
      },
      usetesting: {
        // Default: `false`
        withContextBackground(contextBackground): { linters+: { settings+: { usetesting+: { 'context-background': contextBackground } } } },
        // Default: `false`
        withContextTodo(contextTodo): { linters+: { settings+: { usetesting+: { 'context-todo': contextTodo } } } },
        // Default: `true`
        withOsChdir(osChdir): { linters+: { settings+: { usetesting+: { 'os-chdir': osChdir } } } },
        // Default: `true`
        withOsCreateTemp(osCreateTemp): { linters+: { settings+: { usetesting+: { 'os-create-temp': osCreateTemp } } } },
        // Default: `true`
        withOsMkdirTemp(osMkdirTemp): { linters+: { settings+: { usetesting+: { 'os-mkdir-temp': osMkdirTemp } } } },
        // Default: `true`
        withOsSetenv(osSetenv): { linters+: { settings+: { usetesting+: { 'os-setenv': osSetenv } } } },
        // Default: `false`
        withOsTempDir(osTempDir): { linters+: { settings+: { usetesting+: { 'os-temp-dir': osTempDir } } } },
      },
      varnamelen: {
        // Transforms each element using the function f.
        mapIgnoreDecls(f): { linters+: { settings+: { varnamelen+: { 'ignore-decls': std.map(f, super['ignore-decls']) } } } },
        // Transforms each element using the function f.
        mapIgnoreNames(f): { linters+: { settings+: { varnamelen+: { 'ignore-names': std.map(f, super['ignore-names']) } } } },
        // Check method receiver names.
        //
        // Default: `false`
        withCheckReceiver(checkReceiver): { linters+: { settings+: { varnamelen+: { 'check-receiver': checkReceiver } } } },
        // Check named return values.
        //
        // Default: `false`
        withCheckReturn(checkReturn): { linters+: { settings+: { varnamelen+: { 'check-return': checkReturn } } } },
        // Check type parameters.
        //
        // Default: `false`
        withCheckTypeParam(checkTypeParam): { linters+: { settings+: { varnamelen+: { 'check-type-param': checkTypeParam } } } },
        // Ignore `ok` variables that hold the bool return value of a channel receive.
        //
        // Default: `false`
        withIgnoreChanRecvOk(ignoreChanRecvOk): { linters+: { settings+: { varnamelen+: { 'ignore-chan-recv-ok': ignoreChanRecvOk } } } },
        // Optional list of variable declarations that should be ignored completely.
        withIgnoreDecls(ignoreDecls): { linters+: { settings+: { varnamelen+: { 'ignore-decls': if std.isArray(v=ignoreDecls) then ignoreDecls else [ignoreDecls] } } } },
        // Optional list of variable declarations that should be ignored completely.
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreDeclsMixin(ignoreDecls): { linters+: { settings+: { varnamelen+: { 'ignore-decls'+: if std.isArray(v=ignoreDecls) then ignoreDecls else [ignoreDecls] } } } },
        // Ignore `ok` variables that hold the bool return value of a map index.
        //
        // Default: `false`
        withIgnoreMapIndexOk(ignoreMapIndexOk): { linters+: { settings+: { varnamelen+: { 'ignore-map-index-ok': ignoreMapIndexOk } } } },
        // Optional list of variable names that should be ignored completely.
        //
        // Default: `[[]]`
        withIgnoreNames(ignoreNames): { linters+: { settings+: { varnamelen+: { 'ignore-names': if std.isArray(v=ignoreNames) then ignoreNames else [ignoreNames] } } } },
        // Optional list of variable names that should be ignored completely.
        //
        // Default: `[[]]`
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreNamesMixin(ignoreNames): { linters+: { settings+: { varnamelen+: { 'ignore-names'+: if std.isArray(v=ignoreNames) then ignoreNames else [ignoreNames] } } } },
        // Ignore `ok` variables that hold the bool return value of a type assertion
        //
        // Default: `false`
        withIgnoreTypeAssertOk(ignoreTypeAssertOk): { linters+: { settings+: { varnamelen+: { 'ignore-type-assert-ok': ignoreTypeAssertOk } } } },
        // Variables used in at most this N-many lines will be ignored.
        //
        // Default: `5`
        withMaxDistance(maxDistance): { linters+: { settings+: { varnamelen+: { 'max-distance': maxDistance } } } },
        // The minimum length of a variable's name that is considered `long`.
        //
        // Default: `3`
        withMinNameLength(minNameLength): { linters+: { settings+: { varnamelen+: { 'min-name-length': minNameLength } } } },
      },
      whitespace: {
        // Enforces newlines (or comments) after every multi-line function signature
        //
        // Default: `false`
        withMultiFunc(multiFunc): { linters+: { settings+: { whitespace+: { 'multi-func': multiFunc } } } },
        // Enforces newlines (or comments) after every multi-line if statement
        //
        // Default: `false`
        withMultiIf(multiIf): { linters+: { settings+: { whitespace+: { 'multi-if': multiIf } } } },
      },
      withAsasalint(asasalint): { linters+: { settings+: { asasalint: asasalint } } },
      // **Note:** This function merges passed data with existing values
      withAsasalintMixin(asasalint): { linters+: { settings+: { asasalint+: asasalint } } },
      withBidichk(bidichk): { linters+: { settings+: { bidichk: bidichk } } },
      // **Note:** This function merges passed data with existing values
      withBidichkMixin(bidichk): { linters+: { settings+: { bidichk+: bidichk } } },
      withBodyclose(bodyclose): { linters+: { settings+: { bodyclose: bodyclose } } },
      // **Note:** This function merges passed data with existing values
      withBodycloseMixin(bodyclose): { linters+: { settings+: { bodyclose+: bodyclose } } },
      withCopyloopvar(copyloopvar): { linters+: { settings+: { copyloopvar: copyloopvar } } },
      // **Note:** This function merges passed data with existing values
      withCopyloopvarMixin(copyloopvar): { linters+: { settings+: { copyloopvar+: copyloopvar } } },
      // The custom section can be used to define linter plugins to be loaded at runtime. See README of golangci-lint for more information.
      // Each custom linter should have a unique name.
      withCustom(custom): { linters+: { settings+: { custom: custom } } },
      // The custom section can be used to define linter plugins to be loaded at runtime. See README of golangci-lint for more information.
      // Each custom linter should have a unique name.
      //
      // **Note:** This function merges passed data with existing values
      withCustomMixin(custom): { linters+: { settings+: { custom+: custom } } },
      withCyclop(cyclop): { linters+: { settings+: { cyclop: cyclop } } },
      // **Note:** This function merges passed data with existing values
      withCyclopMixin(cyclop): { linters+: { settings+: { cyclop+: cyclop } } },
      withDecorder(decorder): { linters+: { settings+: { decorder: decorder } } },
      // **Note:** This function merges passed data with existing values
      withDecorderMixin(decorder): { linters+: { settings+: { decorder+: decorder } } },
      withDepguard(depguard): { linters+: { settings+: { depguard: depguard } } },
      // **Note:** This function merges passed data with existing values
      withDepguardMixin(depguard): { linters+: { settings+: { depguard+: depguard } } },
      withDogsled(dogsled): { linters+: { settings+: { dogsled: dogsled } } },
      // **Note:** This function merges passed data with existing values
      withDogsledMixin(dogsled): { linters+: { settings+: { dogsled+: dogsled } } },
      withDupl(dupl): { linters+: { settings+: { dupl: dupl } } },
      // **Note:** This function merges passed data with existing values
      withDuplMixin(dupl): { linters+: { settings+: { dupl+: dupl } } },
      withDupword(dupword): { linters+: { settings+: { dupword: dupword } } },
      // **Note:** This function merges passed data with existing values
      withDupwordMixin(dupword): { linters+: { settings+: { dupword+: dupword } } },
      withEmbeddedstructfieldcheck(embeddedstructfieldcheck): { linters+: { settings+: { embeddedstructfieldcheck: embeddedstructfieldcheck } } },
      // **Note:** This function merges passed data with existing values
      withEmbeddedstructfieldcheckMixin(embeddedstructfieldcheck): { linters+: { settings+: { embeddedstructfieldcheck+: embeddedstructfieldcheck } } },
      withErrcheck(errcheck): { linters+: { settings+: { errcheck: errcheck } } },
      // **Note:** This function merges passed data with existing values
      withErrcheckMixin(errcheck): { linters+: { settings+: { errcheck+: errcheck } } },
      withErrchkjson(errchkjson): { linters+: { settings+: { errchkjson: errchkjson } } },
      // **Note:** This function merges passed data with existing values
      withErrchkjsonMixin(errchkjson): { linters+: { settings+: { errchkjson+: errchkjson } } },
      withErrorlint(errorlint): { linters+: { settings+: { errorlint: errorlint } } },
      // **Note:** This function merges passed data with existing values
      withErrorlintMixin(errorlint): { linters+: { settings+: { errorlint+: errorlint } } },
      withExhaustive(exhaustive): { linters+: { settings+: { exhaustive: exhaustive } } },
      // **Note:** This function merges passed data with existing values
      withExhaustiveMixin(exhaustive): { linters+: { settings+: { exhaustive+: exhaustive } } },
      withExhaustruct(exhaustruct): { linters+: { settings+: { exhaustruct: exhaustruct } } },
      // **Note:** This function merges passed data with existing values
      withExhaustructMixin(exhaustruct): { linters+: { settings+: { exhaustruct+: exhaustruct } } },
      withFatcontext(fatcontext): { linters+: { settings+: { fatcontext: fatcontext } } },
      // **Note:** This function merges passed data with existing values
      withFatcontextMixin(fatcontext): { linters+: { settings+: { fatcontext+: fatcontext } } },
      withForbidigo(forbidigo): { linters+: { settings+: { forbidigo: forbidigo } } },
      // **Note:** This function merges passed data with existing values
      withForbidigoMixin(forbidigo): { linters+: { settings+: { forbidigo+: forbidigo } } },
      withFuncorder(funcorder): { linters+: { settings+: { funcorder: funcorder } } },
      // **Note:** This function merges passed data with existing values
      withFuncorderMixin(funcorder): { linters+: { settings+: { funcorder+: funcorder } } },
      withFunlen(funlen): { linters+: { settings+: { funlen: funlen } } },
      // **Note:** This function merges passed data with existing values
      withFunlenMixin(funlen): { linters+: { settings+: { funlen+: funlen } } },
      withGinkgolinter(ginkgolinter): { linters+: { settings+: { ginkgolinter: ginkgolinter } } },
      // **Note:** This function merges passed data with existing values
      withGinkgolinterMixin(ginkgolinter): { linters+: { settings+: { ginkgolinter+: ginkgolinter } } },
      withGochecksumtype(gochecksumtype): { linters+: { settings+: { gochecksumtype: gochecksumtype } } },
      // **Note:** This function merges passed data with existing values
      withGochecksumtypeMixin(gochecksumtype): { linters+: { settings+: { gochecksumtype+: gochecksumtype } } },
      withGocognit(gocognit): { linters+: { settings+: { gocognit: gocognit } } },
      // **Note:** This function merges passed data with existing values
      withGocognitMixin(gocognit): { linters+: { settings+: { gocognit+: gocognit } } },
      withGoconst(goconst): { linters+: { settings+: { goconst: goconst } } },
      // **Note:** This function merges passed data with existing values
      withGoconstMixin(goconst): { linters+: { settings+: { goconst+: goconst } } },
      withGocritic(gocritic): { linters+: { settings+: { gocritic: gocritic } } },
      // **Note:** This function merges passed data with existing values
      withGocriticMixin(gocritic): { linters+: { settings+: { gocritic+: gocritic } } },
      withGocyclo(gocyclo): { linters+: { settings+: { gocyclo: gocyclo } } },
      // **Note:** This function merges passed data with existing values
      withGocycloMixin(gocyclo): { linters+: { settings+: { gocyclo+: gocyclo } } },
      withGodoclint(godoclint): { linters+: { settings+: { godoclint: godoclint } } },
      // **Note:** This function merges passed data with existing values
      withGodoclintMixin(godoclint): { linters+: { settings+: { godoclint+: godoclint } } },
      withGodot(godot): { linters+: { settings+: { godot: godot } } },
      // **Note:** This function merges passed data with existing values
      withGodotMixin(godot): { linters+: { settings+: { godot+: godot } } },
      withGodox(godox): { linters+: { settings+: { godox: godox } } },
      // **Note:** This function merges passed data with existing values
      withGodoxMixin(godox): { linters+: { settings+: { godox+: godox } } },
      withGoheader(goheader): { linters+: { settings+: { goheader: goheader } } },
      // **Note:** This function merges passed data with existing values
      withGoheaderMixin(goheader): { linters+: { settings+: { goheader+: goheader } } },
      withGomoddirectives(gomoddirectives): { linters+: { settings+: { gomoddirectives: gomoddirectives } } },
      // **Note:** This function merges passed data with existing values
      withGomoddirectivesMixin(gomoddirectives): { linters+: { settings+: { gomoddirectives+: gomoddirectives } } },
      withGomodguard(gomodguard): { linters+: { settings+: { gomodguard: gomodguard } } },
      // **Note:** This function merges passed data with existing values
      withGomodguardMixin(gomodguard): { linters+: { settings+: { gomodguard+: gomodguard } } },
      withGomodguardV2(gomodguardV2): { linters+: { settings+: { gomodguard_v2: gomodguardV2 } } },
      // **Note:** This function merges passed data with existing values
      withGomodguardV2Mixin(gomodguardV2): { linters+: { settings+: { gomodguard_v2+: gomodguardV2 } } },
      withGosec(gosec): { linters+: { settings+: { gosec: gosec } } },
      // **Note:** This function merges passed data with existing values
      withGosecMixin(gosec): { linters+: { settings+: { gosec+: gosec } } },
      withGosmopolitan(gosmopolitan): { linters+: { settings+: { gosmopolitan: gosmopolitan } } },
      // **Note:** This function merges passed data with existing values
      withGosmopolitanMixin(gosmopolitan): { linters+: { settings+: { gosmopolitan+: gosmopolitan } } },
      withGovet(govet): { linters+: { settings+: { govet: govet } } },
      // **Note:** This function merges passed data with existing values
      withGovetMixin(govet): { linters+: { settings+: { govet+: govet } } },
      withGrouper(grouper): { linters+: { settings+: { grouper: grouper } } },
      // **Note:** This function merges passed data with existing values
      withGrouperMixin(grouper): { linters+: { settings+: { grouper+: grouper } } },
      withIface(iface): { linters+: { settings+: { iface: iface } } },
      // **Note:** This function merges passed data with existing values
      withIfaceMixin(iface): { linters+: { settings+: { iface+: iface } } },
      withImportas(importas): { linters+: { settings+: { importas: importas } } },
      // **Note:** This function merges passed data with existing values
      withImportasMixin(importas): { linters+: { settings+: { importas+: importas } } },
      withInamedparam(inamedparam): { linters+: { settings+: { inamedparam: inamedparam } } },
      // **Note:** This function merges passed data with existing values
      withInamedparamMixin(inamedparam): { linters+: { settings+: { inamedparam+: inamedparam } } },
      withIneffassign(ineffassign): { linters+: { settings+: { ineffassign: ineffassign } } },
      // **Note:** This function merges passed data with existing values
      withIneffassignMixin(ineffassign): { linters+: { settings+: { ineffassign+: ineffassign } } },
      withInterfacebloat(interfacebloat): { linters+: { settings+: { interfacebloat: interfacebloat } } },
      // **Note:** This function merges passed data with existing values
      withInterfacebloatMixin(interfacebloat): { linters+: { settings+: { interfacebloat+: interfacebloat } } },
      withIotamixing(iotamixing): { linters+: { settings+: { iotamixing: iotamixing } } },
      // **Note:** This function merges passed data with existing values
      withIotamixingMixin(iotamixing): { linters+: { settings+: { iotamixing+: iotamixing } } },
      // Use either `reject` or `allow` properties for interfaces matching.
      withIreturn(ireturn): { linters+: { settings+: { ireturn: ireturn } } },
      // Use either `reject` or `allow` properties for interfaces matching.
      //
      // **Note:** This function merges passed data with existing values
      withIreturnMixin(ireturn): { linters+: { settings+: { ireturn+: ireturn } } },
      withLll(lll): { linters+: { settings+: { lll: lll } } },
      // **Note:** This function merges passed data with existing values
      withLllMixin(lll): { linters+: { settings+: { lll+: lll } } },
      withLoggercheck(loggercheck): { linters+: { settings+: { loggercheck: loggercheck } } },
      // **Note:** This function merges passed data with existing values
      withLoggercheckMixin(loggercheck): { linters+: { settings+: { loggercheck+: loggercheck } } },
      // Maintainability index https://docs.microsoft.com/en-us/visualstudio/code-quality/code-metrics-maintainability-index-range-and-meaning?view=vs-2022
      withMaintidx(maintidx): { linters+: { settings+: { maintidx: maintidx } } },
      // Maintainability index https://docs.microsoft.com/en-us/visualstudio/code-quality/code-metrics-maintainability-index-range-and-meaning?view=vs-2022
      //
      // **Note:** This function merges passed data with existing values
      withMaintidxMixin(maintidx): { linters+: { settings+: { maintidx+: maintidx } } },
      withMakezero(makezero): { linters+: { settings+: { makezero: makezero } } },
      // **Note:** This function merges passed data with existing values
      withMakezeroMixin(makezero): { linters+: { settings+: { makezero+: makezero } } },
      // Correct spellings using locale preferences for US or UK. Default is to use a neutral variety of English.
      withMisspell(misspell): { linters+: { settings+: { misspell: misspell } } },
      // Correct spellings using locale preferences for US or UK. Default is to use a neutral variety of English.
      //
      // **Note:** This function merges passed data with existing values
      withMisspellMixin(misspell): { linters+: { settings+: { misspell+: misspell } } },
      withMnd(mnd): { linters+: { settings+: { mnd: mnd } } },
      // **Note:** This function merges passed data with existing values
      withMndMixin(mnd): { linters+: { settings+: { mnd+: mnd } } },
      withModernize(modernize): { linters+: { settings+: { modernize: modernize } } },
      // **Note:** This function merges passed data with existing values
      withModernizeMixin(modernize): { linters+: { settings+: { modernize+: modernize } } },
      withMusttag(musttag): { linters+: { settings+: { musttag: musttag } } },
      // **Note:** This function merges passed data with existing values
      withMusttagMixin(musttag): { linters+: { settings+: { musttag+: musttag } } },
      withNakedret(nakedret): { linters+: { settings+: { nakedret: nakedret } } },
      // **Note:** This function merges passed data with existing values
      withNakedretMixin(nakedret): { linters+: { settings+: { nakedret+: nakedret } } },
      withNestif(nestif): { linters+: { settings+: { nestif: nestif } } },
      // **Note:** This function merges passed data with existing values
      withNestifMixin(nestif): { linters+: { settings+: { nestif+: nestif } } },
      withNilnil(nilnil): { linters+: { settings+: { nilnil: nilnil } } },
      // **Note:** This function merges passed data with existing values
      withNilnilMixin(nilnil): { linters+: { settings+: { nilnil+: nilnil } } },
      withNlreturn(nlreturn): { linters+: { settings+: { nlreturn: nlreturn } } },
      // **Note:** This function merges passed data with existing values
      withNlreturnMixin(nlreturn): { linters+: { settings+: { nlreturn+: nlreturn } } },
      withNolintlint(nolintlint): { linters+: { settings+: { nolintlint: nolintlint } } },
      // **Note:** This function merges passed data with existing values
      withNolintlintMixin(nolintlint): { linters+: { settings+: { nolintlint+: nolintlint } } },
      withNonamedreturns(nonamedreturns): { linters+: { settings+: { nonamedreturns: nonamedreturns } } },
      // **Note:** This function merges passed data with existing values
      withNonamedreturnsMixin(nonamedreturns): { linters+: { settings+: { nonamedreturns+: nonamedreturns } } },
      withParalleltest(paralleltest): { linters+: { settings+: { paralleltest: paralleltest } } },
      // **Note:** This function merges passed data with existing values
      withParalleltestMixin(paralleltest): { linters+: { settings+: { paralleltest+: paralleltest } } },
      withPerfsprint(perfsprint): { linters+: { settings+: { perfsprint: perfsprint } } },
      // **Note:** This function merges passed data with existing values
      withPerfsprintMixin(perfsprint): { linters+: { settings+: { perfsprint+: perfsprint } } },
      // We do not recommend using this linter before doing performance profiling.
      // For most programs usage of `prealloc` will be premature optimization.
      withPrealloc(prealloc): { linters+: { settings+: { prealloc: prealloc } } },
      // We do not recommend using this linter before doing performance profiling.
      // For most programs usage of `prealloc` will be premature optimization.
      //
      // **Note:** This function merges passed data with existing values
      withPreallocMixin(prealloc): { linters+: { settings+: { prealloc+: prealloc } } },
      withPredeclared(predeclared): { linters+: { settings+: { predeclared: predeclared } } },
      // **Note:** This function merges passed data with existing values
      withPredeclaredMixin(predeclared): { linters+: { settings+: { predeclared+: predeclared } } },
      withPromlinter(promlinter): { linters+: { settings+: { promlinter: promlinter } } },
      // **Note:** This function merges passed data with existing values
      withPromlinterMixin(promlinter): { linters+: { settings+: { promlinter+: promlinter } } },
      withProtogetter(protogetter): { linters+: { settings+: { protogetter: protogetter } } },
      // **Note:** This function merges passed data with existing values
      withProtogetterMixin(protogetter): { linters+: { settings+: { protogetter+: protogetter } } },
      withReassign(reassign): { linters+: { settings+: { reassign: reassign } } },
      // **Note:** This function merges passed data with existing values
      withReassignMixin(reassign): { linters+: { settings+: { reassign+: reassign } } },
      withRecvcheck(recvcheck): { linters+: { settings+: { recvcheck: recvcheck } } },
      // **Note:** This function merges passed data with existing values
      withRecvcheckMixin(recvcheck): { linters+: { settings+: { recvcheck+: recvcheck } } },
      withRevive(revive): { linters+: { settings+: { revive: revive } } },
      // **Note:** This function merges passed data with existing values
      withReviveMixin(revive): { linters+: { settings+: { revive+: revive } } },
      withRowserrcheck(rowserrcheck): { linters+: { settings+: { rowserrcheck: rowserrcheck } } },
      // **Note:** This function merges passed data with existing values
      withRowserrcheckMixin(rowserrcheck): { linters+: { settings+: { rowserrcheck+: rowserrcheck } } },
      withSloglint(sloglint): { linters+: { settings+: { sloglint: sloglint } } },
      // **Note:** This function merges passed data with existing values
      withSloglintMixin(sloglint): { linters+: { settings+: { sloglint+: sloglint } } },
      withSpancheck(spancheck): { linters+: { settings+: { spancheck: spancheck } } },
      // **Note:** This function merges passed data with existing values
      withSpancheckMixin(spancheck): { linters+: { settings+: { spancheck+: spancheck } } },
      withStaticcheck(staticcheck): { linters+: { settings+: { staticcheck: staticcheck } } },
      // **Note:** This function merges passed data with existing values
      withStaticcheckMixin(staticcheck): { linters+: { settings+: { staticcheck+: staticcheck } } },
      withTagalign(tagalign): { linters+: { settings+: { tagalign: tagalign } } },
      // **Note:** This function merges passed data with existing values
      withTagalignMixin(tagalign): { linters+: { settings+: { tagalign+: tagalign } } },
      withTagliatelle(tagliatelle): { linters+: { settings+: { tagliatelle: tagliatelle } } },
      // **Note:** This function merges passed data with existing values
      withTagliatelleMixin(tagliatelle): { linters+: { settings+: { tagliatelle+: tagliatelle } } },
      withTestifylint(testifylint): { linters+: { settings+: { testifylint: testifylint } } },
      // **Note:** This function merges passed data with existing values
      withTestifylintMixin(testifylint): { linters+: { settings+: { testifylint+: testifylint } } },
      withTestpackage(testpackage): { linters+: { settings+: { testpackage: testpackage } } },
      // **Note:** This function merges passed data with existing values
      withTestpackageMixin(testpackage): { linters+: { settings+: { testpackage+: testpackage } } },
      withThelper(thelper): { linters+: { settings+: { thelper: thelper } } },
      // **Note:** This function merges passed data with existing values
      withThelperMixin(thelper): { linters+: { settings+: { thelper+: thelper } } },
      withUnconvert(unconvert): { linters+: { settings+: { unconvert: unconvert } } },
      // **Note:** This function merges passed data with existing values
      withUnconvertMixin(unconvert): { linters+: { settings+: { unconvert+: unconvert } } },
      withUnparam(unparam): { linters+: { settings+: { unparam: unparam } } },
      // **Note:** This function merges passed data with existing values
      withUnparamMixin(unparam): { linters+: { settings+: { unparam+: unparam } } },
      withUnqueryvet(unqueryvet): { linters+: { settings+: { unqueryvet: unqueryvet } } },
      // **Note:** This function merges passed data with existing values
      withUnqueryvetMixin(unqueryvet): { linters+: { settings+: { unqueryvet+: unqueryvet } } },
      withUnused(unused): { linters+: { settings+: { unused: unused } } },
      // **Note:** This function merges passed data with existing values
      withUnusedMixin(unused): { linters+: { settings+: { unused+: unused } } },
      withUsestdlibvars(usestdlibvars): { linters+: { settings+: { usestdlibvars: usestdlibvars } } },
      // **Note:** This function merges passed data with existing values
      withUsestdlibvarsMixin(usestdlibvars): { linters+: { settings+: { usestdlibvars+: usestdlibvars } } },
      withUsetesting(usetesting): { linters+: { settings+: { usetesting: usetesting } } },
      // **Note:** This function merges passed data with existing values
      withUsetestingMixin(usetesting): { linters+: { settings+: { usetesting+: usetesting } } },
      withVarnamelen(varnamelen): { linters+: { settings+: { varnamelen: varnamelen } } },
      // **Note:** This function merges passed data with existing values
      withVarnamelenMixin(varnamelen): { linters+: { settings+: { varnamelen+: varnamelen } } },
      withWhitespace(whitespace): { linters+: { settings+: { whitespace: whitespace } } },
      // **Note:** This function merges passed data with existing values
      withWhitespaceMixin(whitespace): { linters+: { settings+: { whitespace+: whitespace } } },
      withWrapcheck(wrapcheck): { linters+: { settings+: { wrapcheck: wrapcheck } } },
      // **Note:** This function merges passed data with existing values
      withWrapcheckMixin(wrapcheck): { linters+: { settings+: { wrapcheck+: wrapcheck } } },
      withWsl(wsl): { linters+: { settings+: { wsl: wsl } } },
      // **Note:** This function merges passed data with existing values
      withWslMixin(wsl): { linters+: { settings+: { wsl+: wsl } } },
      withWslV5(wslV5): { linters+: { settings+: { wsl_v5: wslV5 } } },
      // **Note:** This function merges passed data with existing values
      withWslV5Mixin(wslV5): { linters+: { settings+: { wsl_v5+: wslV5 } } },
      wrapcheck: {
        // Transforms each element using the function f.
        mapExtraIgnoreSigs(f): { linters+: { settings+: { wrapcheck+: { 'extra-ignore-sigs': std.map(f, super['extra-ignore-sigs']) } } } },
        // Transforms each element using the function f.
        mapIgnoreInterfaceRegexps(f): { linters+: { settings+: { wrapcheck+: { 'ignore-interface-regexps': std.map(f, super['ignore-interface-regexps']) } } } },
        // Transforms each element using the function f.
        mapIgnorePackageGlobs(f): { linters+: { settings+: { wrapcheck+: { 'ignore-package-globs': std.map(f, super['ignore-package-globs']) } } } },
        // Transforms each element using the function f.
        mapIgnoreSigRegexps(f): { linters+: { settings+: { wrapcheck+: { 'ignore-sig-regexps': std.map(f, super['ignore-sig-regexps']) } } } },
        // Transforms each element using the function f.
        mapIgnoreSigs(f): { linters+: { settings+: { wrapcheck+: { 'ignore-sigs': std.map(f, super['ignore-sigs']) } } } },
        // An array of strings specifying additional substrings of signatures to ignore.
        //
        // Default: `[".CustomError(",".SpecificWrap("]`
        withExtraIgnoreSigs(extraIgnoreSigs): { linters+: { settings+: { wrapcheck+: { 'extra-ignore-sigs': if std.isArray(v=extraIgnoreSigs) then extraIgnoreSigs else [extraIgnoreSigs] } } } },
        // An array of strings specifying additional substrings of signatures to ignore.
        //
        // Default: `[".CustomError(",".SpecificWrap("]`
        //
        // **Note:** This function appends passed data to existing values
        withExtraIgnoreSigsMixin(extraIgnoreSigs): { linters+: { settings+: { wrapcheck+: { 'extra-ignore-sigs'+: if std.isArray(v=extraIgnoreSigs) then extraIgnoreSigs else [extraIgnoreSigs] } } } },
        // An array of glob patterns which, if matched to an underlying interface name, will ignore unwrapped errors returned from a function whose call is defined on the given interface.
        //
        // Default: `[""]`
        withIgnoreInterfaceRegexps(ignoreInterfaceRegexps): { linters+: { settings+: { wrapcheck+: { 'ignore-interface-regexps': if std.isArray(v=ignoreInterfaceRegexps) then ignoreInterfaceRegexps else [ignoreInterfaceRegexps] } } } },
        // An array of glob patterns which, if matched to an underlying interface name, will ignore unwrapped errors returned from a function whose call is defined on the given interface.
        //
        // Default: `[""]`
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreInterfaceRegexpsMixin(ignoreInterfaceRegexps): { linters+: { settings+: { wrapcheck+: { 'ignore-interface-regexps'+: if std.isArray(v=ignoreInterfaceRegexps) then ignoreInterfaceRegexps else [ignoreInterfaceRegexps] } } } },
        // An array of glob patterns which, if any match the package of the function returning the error, will skip wrapcheck analysis for this error.
        //
        // Default: `[""]`
        withIgnorePackageGlobs(ignorePackageGlobs): { linters+: { settings+: { wrapcheck+: { 'ignore-package-globs': if std.isArray(v=ignorePackageGlobs) then ignorePackageGlobs else [ignorePackageGlobs] } } } },
        // An array of glob patterns which, if any match the package of the function returning the error, will skip wrapcheck analysis for this error.
        //
        // Default: `[""]`
        //
        // **Note:** This function appends passed data to existing values
        withIgnorePackageGlobsMixin(ignorePackageGlobs): { linters+: { settings+: { wrapcheck+: { 'ignore-package-globs'+: if std.isArray(v=ignorePackageGlobs) then ignorePackageGlobs else [ignorePackageGlobs] } } } },
        // An array of strings which specify regular expressions of signatures to ignore.
        //
        // Default: `[""]`
        withIgnoreSigRegexps(ignoreSigRegexps): { linters+: { settings+: { wrapcheck+: { 'ignore-sig-regexps': if std.isArray(v=ignoreSigRegexps) then ignoreSigRegexps else [ignoreSigRegexps] } } } },
        // An array of strings which specify regular expressions of signatures to ignore.
        //
        // Default: `[""]`
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreSigRegexpsMixin(ignoreSigRegexps): { linters+: { settings+: { wrapcheck+: { 'ignore-sig-regexps'+: if std.isArray(v=ignoreSigRegexps) then ignoreSigRegexps else [ignoreSigRegexps] } } } },
        // An array of strings which specify substrings of signatures to ignore.
        //
        // Default: `[".Errorf(","errors.New(","errors.Unwrap(",".Wrap(",".Wrapf(",".WithMessage(",".WithMessagef(",".WithStack("]`
        withIgnoreSigs(ignoreSigs): { linters+: { settings+: { wrapcheck+: { 'ignore-sigs': if std.isArray(v=ignoreSigs) then ignoreSigs else [ignoreSigs] } } } },
        // An array of strings which specify substrings of signatures to ignore.
        //
        // Default: `[".Errorf(","errors.New(","errors.Unwrap(",".Wrap(",".Wrapf(",".WithMessage(",".WithMessagef(",".WithStack("]`
        //
        // **Note:** This function appends passed data to existing values
        withIgnoreSigsMixin(ignoreSigs): { linters+: { settings+: { wrapcheck+: { 'ignore-sigs'+: if std.isArray(v=ignoreSigs) then ignoreSigs else [ignoreSigs] } } } },
        // Determines whether wrapcheck should report errors returned from inside the package.
        //
        // Default: `false`
        withReportInternalErrors(reportInternalErrors): { linters+: { settings+: { wrapcheck+: { 'report-internal-errors': reportInternalErrors } } } },
      },
      wsl: {
        // Transforms each element using the function f.
        mapAllowCuddleWithCalls(f): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-calls': std.map(f, super['allow-cuddle-with-calls']) } } } },
        // Transforms each element using the function f.
        mapAllowCuddleWithRhs(f): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-rhs': std.map(f, super['allow-cuddle-with-rhs']) } } } },
        // Transforms each element using the function f.
        mapErrorVariableNames(f): { linters+: { settings+: { wsl+: { 'error-variable-names': std.map(f, super['error-variable-names']) } } } },
        // Controls if you may cuddle assignments and anything without needing an empty line between them.
        //
        // Default: `false`
        withAllowAssignAndAnything(allowAssignAndAnything): { linters+: { settings+: { wsl+: { 'allow-assign-and-anything': allowAssignAndAnything } } } },
        // Allow calls and assignments to be cuddled as long as the lines have any matching variables, fields or types.
        //
        // Default: `true`
        withAllowAssignAndCall(allowAssignAndCall): { linters+: { settings+: { wsl+: { 'allow-assign-and-call': allowAssignAndCall } } } },
        // Allow declarations (var) to be cuddled.
        //
        // Default: `false`
        withAllowCuddleDeclarations(allowCuddleDeclarations): { linters+: { settings+: { wsl+: { 'allow-cuddle-declarations': allowCuddleDeclarations } } } },
        // Allow cuddling with any block as long as the variable is used somewhere in the block
        //
        // Default: `false`
        withAllowCuddleUsedInBlock(allowCuddleUsedInBlock): { linters+: { settings+: { wsl+: { 'allow-cuddle-used-in-block': allowCuddleUsedInBlock } } } },
        // A list of call idents that everything can be cuddled with.
        withAllowCuddleWithCalls(allowCuddleWithCalls): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-calls': if std.isArray(v=allowCuddleWithCalls) then allowCuddleWithCalls else [allowCuddleWithCalls] } } } },
        // A list of call idents that everything can be cuddled with.
        //
        // **Note:** This function appends passed data to existing values
        withAllowCuddleWithCallsMixin(allowCuddleWithCalls): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-calls'+: if std.isArray(v=allowCuddleWithCalls) then allowCuddleWithCalls else [allowCuddleWithCalls] } } } },
        // AllowCuddleWithRHS is a list of right hand side variables that is allowed to be cuddled with anything.
        withAllowCuddleWithRhs(allowCuddleWithRhs): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-rhs': if std.isArray(v=allowCuddleWithRhs) then allowCuddleWithRhs else [allowCuddleWithRhs] } } } },
        // AllowCuddleWithRHS is a list of right hand side variables that is allowed to be cuddled with anything.
        //
        // **Note:** This function appends passed data to existing values
        withAllowCuddleWithRhsMixin(allowCuddleWithRhs): { linters+: { settings+: { wsl+: { 'allow-cuddle-with-rhs'+: if std.isArray(v=allowCuddleWithRhs) then allowCuddleWithRhs else [allowCuddleWithRhs] } } } },
        // Allow multiline assignments to be cuddled.
        //
        // Default: `true`
        withAllowMultilineAssign(allowMultilineAssign): { linters+: { settings+: { wsl+: { 'allow-multiline-assign': allowMultilineAssign } } } },
        // Allow leading comments to be separated with empty lines.
        //
        // Default: `false`
        withAllowSeparatedLeadingComment(allowSeparatedLeadingComment): { linters+: { settings+: { wsl+: { 'allow-separated-leading-comment': allowSeparatedLeadingComment } } } },
        // Allow trailing comments in ending of blocks.
        //
        // Default: `false`
        withAllowTrailingComment(allowTrailingComment): { linters+: { settings+: { wsl+: { 'allow-trailing-comment': allowTrailingComment } } } },
        // When force-err-cuddling is enabled this is a list of names used for error variables to check for in the conditional.
        withErrorVariableNames(errorVariableNames): { linters+: { settings+: { wsl+: { 'error-variable-names': if std.isArray(v=errorVariableNames) then errorVariableNames else [errorVariableNames] } } } },
        // When force-err-cuddling is enabled this is a list of names used for error variables to check for in the conditional.
        //
        // **Note:** This function appends passed data to existing values
        withErrorVariableNamesMixin(errorVariableNames): { linters+: { settings+: { wsl+: { 'error-variable-names'+: if std.isArray(v=errorVariableNames) then errorVariableNames else [errorVariableNames] } } } },
        // Force newlines in end of case at this limit (0 = never).
        //
        // Default: `0`
        withForceCaseTrailingWhitespace(forceCaseTrailingWhitespace): { linters+: { settings+: { wsl+: { 'force-case-trailing-whitespace': forceCaseTrailingWhitespace } } } },
        // Causes an error when an If statement that checks an error variable doesn't cuddle with the assignment of that variable.
        //
        // Default: `false`
        withForceErrCuddling(forceErrCuddling): { linters+: { settings+: { wsl+: { 'force-err-cuddling': forceErrCuddling } } } },
        // Causes an error if a short declaration (:=) cuddles with anything other than another short declaration.
        //
        // Default: `false`
        withForceShortDeclCuddling(forceShortDeclCuddling): { linters+: { settings+: { wsl+: { 'force-short-decl-cuddling': forceShortDeclCuddling } } } },
        // If true, append is only allowed to be cuddled if appending value is matching variables, fields or types on line above.
        //
        // Default: `true`
        withStrictAppend(strictAppend): { linters+: { settings+: { wsl+: { 'strict-append': strictAppend } } } },
      },
      wslV5: {
        // Transforms each element using the function f.
        mapDisable(f): { linters+: { settings+: { wsl_v5+: { disable: std.map(f, super.disable) } } } },
        // Transforms each element using the function f.
        mapEnable(f): { linters+: { settings+: { wsl_v5+: { enable: std.map(f, super.enable) } } } },
        // Default: `true`
        withAllowFirstInBlock(allowFirstInBlock): { linters+: { settings+: { wsl_v5+: { 'allow-first-in-block': allowFirstInBlock } } } },
        // Default: `false`
        withAllowWholeBlock(allowWholeBlock): { linters+: { settings+: { wsl_v5+: { 'allow-whole-block': allowWholeBlock } } } },
        // Default: `2`
        withBranchMaxLines(branchMaxLines): { linters+: { settings+: { wsl_v5+: { 'branch-max-lines': branchMaxLines } } } },
        // Default: `0`
        withCaseMaxLines(caseMaxLines): { linters+: { settings+: { wsl_v5+: { 'case-max-lines': caseMaxLines } } } },
        // Default: `1`
        withCuddleMaxStatements(cuddleMaxStatements): { linters+: { settings+: { wsl_v5+: { 'cuddle-max-statements': cuddleMaxStatements } } } },
        // Allowed values: `"all"`, `"none"`, `"default"`, `""`
        //
        // Default: `"default"`
        withDefault(default): { linters+: { settings+: { wsl_v5+: { default: default } } } },
        withDisable(disable): { linters+: { settings+: { wsl_v5+: { disable: if std.isArray(v=disable) then disable else [disable] } } } },
        // **Note:** This function appends passed data to existing values
        withDisableMixin(disable): { linters+: { settings+: { wsl_v5+: { disable+: if std.isArray(v=disable) then disable else [disable] } } } },
        withEnable(enable): { linters+: { settings+: { wsl_v5+: { enable: if std.isArray(v=enable) then enable else [enable] } } } },
        // **Note:** This function appends passed data to existing values
        withEnableMixin(enable): { linters+: { settings+: { wsl_v5+: { enable+: if std.isArray(v=enable) then enable else [enable] } } } },
      },
    },
    // Allowed values: `"standard"`, `"all"`, `"none"`, `"fast"`
    withDefault(default): { linters+: { default: default } },
    // List of disabled linters.
    withDisable(disable): { linters+: { disable: if std.isArray(v=disable) then disable else [disable] } },
    // List of disabled linters.
    //
    // **Note:** This function appends passed data to existing values
    withDisableMixin(disable): { linters+: { disable+: if std.isArray(v=disable) then disable else [disable] } },
    // List of enabled linters.
    withEnable(enable): { linters+: { enable: if std.isArray(v=enable) then enable else [enable] } },
    // List of enabled linters.
    //
    // **Note:** This function appends passed data to existing values
    withEnableMixin(enable): { linters+: { enable+: if std.isArray(v=enable) then enable else [enable] } },
    withExclusions(exclusions): { linters+: { exclusions: exclusions } },
    // **Note:** This function merges passed data with existing values
    withExclusionsMixin(exclusions): { linters+: { exclusions+: exclusions } },
    // All available settings of specific linters.
    withSettings(settings): { linters+: { settings: settings } },
    // All available settings of specific linters.
    //
    // **Note:** This function merges passed data with existing values
    withSettingsMixin(settings): { linters+: { settings+: settings } },
  },
  // Output configuration options.
  output: {
    // Output formats to use.
    formats: {
      checkstyle: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { checkstyle+: { path: path } } } },
      },
      codeClimate: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { 'code-climate'+: { path: path } } } },
      },
      html: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { html+: { path: path } } } },
      },
      json: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { json+: { path: path } } } },
      },
      junitXml: {
        // Default: `true`
        withExtended(extended): { output+: { formats+: { 'junit-xml'+: { extended: extended } } } },
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { 'junit-xml'+: { path: path } } } },
      },
      sarif: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { sarif+: { path: path } } } },
      },
      tab: {
        // Default: `true`
        withColors(colors): { output+: { formats+: { tab+: { colors: colors } } } },
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { tab+: { path: path } } } },
        // Default: `true`
        withPrintLinterName(printLinterName): { output+: { formats+: { tab+: { 'print-linter-name': printLinterName } } } },
      },
      teamcity: {
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { teamcity+: { path: path } } } },
      },
      text: {
        // Default: `true`
        withColors(colors): { output+: { formats+: { text+: { colors: colors } } } },
        // Allowed values: `"stdout"`, `"stderr"`
        withPath(path): { output+: { formats+: { text+: { path: path } } } },
        // Default: `true`
        withPrintIssuedLines(printIssuedLines): { output+: { formats+: { text+: { 'print-issued-lines': printIssuedLines } } } },
        // Default: `true`
        withPrintLinterName(printLinterName): { output+: { formats+: { text+: { 'print-linter-name': printLinterName } } } },
      },
      withCheckstyle(checkstyle): { output+: { formats+: { checkstyle: checkstyle } } },
      // **Note:** This function merges passed data with existing values
      withCheckstyleMixin(checkstyle): { output+: { formats+: { checkstyle+: checkstyle } } },
      withCodeClimate(codeClimate): { output+: { formats+: { 'code-climate': codeClimate } } },
      // **Note:** This function merges passed data with existing values
      withCodeClimateMixin(codeClimate): { output+: { formats+: { 'code-climate'+: codeClimate } } },
      withHtml(html): { output+: { formats+: { html: html } } },
      // **Note:** This function merges passed data with existing values
      withHtmlMixin(html): { output+: { formats+: { html+: html } } },
      withJson(json): { output+: { formats+: { json: json } } },
      // **Note:** This function merges passed data with existing values
      withJsonMixin(json): { output+: { formats+: { json+: json } } },
      withJunitXml(junitXml): { output+: { formats+: { 'junit-xml': junitXml } } },
      // **Note:** This function merges passed data with existing values
      withJunitXmlMixin(junitXml): { output+: { formats+: { 'junit-xml'+: junitXml } } },
      withSarif(sarif): { output+: { formats+: { sarif: sarif } } },
      // **Note:** This function merges passed data with existing values
      withSarifMixin(sarif): { output+: { formats+: { sarif+: sarif } } },
      withTab(tab): { output+: { formats+: { tab: tab } } },
      // **Note:** This function merges passed data with existing values
      withTabMixin(tab): { output+: { formats+: { tab+: tab } } },
      withTeamcity(teamcity): { output+: { formats+: { teamcity: teamcity } } },
      // **Note:** This function merges passed data with existing values
      withTeamcityMixin(teamcity): { output+: { formats+: { teamcity+: teamcity } } },
      withText(text): { output+: { formats+: { text: text } } },
      // **Note:** This function merges passed data with existing values
      withTextMixin(text): { output+: { formats+: { text+: text } } },
    },
    // Transforms each element using the function f.
    mapSortOrder(f): { output+: { 'sort-order': std.map(f, super['sort-order']) } },
    // Output formats to use.
    withFormats(formats): { output+: { formats: formats } },
    // Output formats to use.
    //
    // **Note:** This function merges passed data with existing values
    withFormatsMixin(formats): { output+: { formats+: formats } },
    // Default: `""`
    withPathMode(pathMode): { output+: { 'path-mode': pathMode } },
    // Add a prefix to the output file references.
    //
    // Default: `""`
    withPathPrefix(pathPrefix): { output+: { 'path-prefix': pathPrefix } },
    // Show statistics per linter.
    //
    // Default: `true`
    withShowStats(showStats): { output+: { 'show-stats': showStats } },
    withSortOrder(sortOrder): { output+: { 'sort-order': if std.isArray(v=sortOrder) then sortOrder else [sortOrder] } },
    // **Note:** This function appends passed data to existing values
    withSortOrderMixin(sortOrder): { output+: { 'sort-order'+: if std.isArray(v=sortOrder) then sortOrder else [sortOrder] } },
  },
  // Options for analysis running,
  run: {
    // Transforms each element using the function f.
    mapBuildTags(f): { run+: { 'build-tags': std.map(f, super['build-tags']) } },
    // Allow multiple parallel golangci-lint instances running. If disabled, golangci-lint acquires file lock on start.
    //
    // Default: `false`
    withAllowParallelRunners(allowParallelRunners): { run+: { 'allow-parallel-runners': allowParallelRunners } },
    // Allow multiple golangci-lint instances running, but serialize them around a lock.
    //
    // Default: `false`
    withAllowSerialRunners(allowSerialRunners): { run+: { 'allow-serial-runners': allowSerialRunners } },
    // List of build tags to pass to all linters.
    //
    // Default: `[]`
    withBuildTags(buildTags): { run+: { 'build-tags': if std.isArray(v=buildTags) then buildTags else [buildTags] } },
    // List of build tags to pass to all linters.
    //
    // Default: `[]`
    //
    // **Note:** This function appends passed data to existing values
    withBuildTagsMixin(buildTags): { run+: { 'build-tags'+: if std.isArray(v=buildTags) then buildTags else [buildTags] } },
    // Number of concurrent runners. Defaults to the number of available CPU cores.
    withConcurrency(concurrency): { run+: { concurrency: concurrency } },
    // Default: `false`
    withEnableBuildVcs(enableBuildVcs): { run+: { 'enable-build-vcs': enableBuildVcs } },
    // Targeted Go version.
    //
    // Default: `"1.17"`
    withGo(go): { run+: { go: go } },
    // Exit code when at least one issue was found.
    //
    // Default: `1`
    withIssuesExitCode(issuesExitCode): { run+: { 'issues-exit-code': issuesExitCode } },
    // Option to pass to "go list -mod={option}".
    // See "go help modules" for more information.
    //
    // Allowed values: `"mod"`, `"readonly"`, `"vendor"`
    withModulesDownloadMode(modulesDownloadMode): { run+: { 'modules-download-mode': modulesDownloadMode } },
    // Allowed values: `"gomod"`, `"gitroot"`, `"cfg"`, `"wd"`
    withRelativePathMode(relativePathMode): { run+: { 'relative-path-mode': relativePathMode } },
    // Enable inclusion of test files.
    //
    // Default: `true`
    withTests(tests): { run+: { tests: tests } },
    // Timeout for the analysis.
    //
    // Default: `"1m"`
    withTimeout(timeout): { run+: { timeout: timeout } },
  },
  severity: {
    // Transforms each element using the function f.
    mapRules(f): { severity+: { rules: std.map(f, super.rules) } },
    // Helpers to construct a single item of `rules`.
    //
    // When a list of severity rules are provided, severity information will be added to lint issues. Severity rules have the same filtering capability as exclude rules except you are allowed to specify one matcher per severity rule.
    // Only affects out formats that support setting severity information.
    rules: {
      // Transforms each element using the function f.
      mapLinters(f): { linters: std.map(f, super.linters) },
      withLinters(linters): { linters: if std.isArray(v=linters) then linters else [linters] },
      // **Note:** This function appends passed data to existing values
      withLintersMixin(linters): { linters+: if std.isArray(v=linters) then linters else [linters] },
      withPath(path): { path: path },
      withPathExcept(pathExcept): { 'path-except': pathExcept },
      withSeverity(severity): { severity: severity },
      withSource(source): { source: source },
      withText(text): { text: text },
    },
    // Set the default severity for issues. If severity rules are defined and the issues do not match or no severity is provided to the rule this will be the default severity applied. Severities should match the supported severity names of the selected out format.
    //
    // Default: `""`
    withDefault(default): { severity+: { default: default } },
    // When a list of severity rules are provided, severity information will be added to lint issues. Severity rules have the same filtering capability as exclude rules except you are allowed to specify one matcher per severity rule.
    // Only affects out formats that support setting severity information.
    //
    // Default: `[]`
    withRules(rules): { severity+: { rules: if std.isArray(v=rules) then rules else [rules] } },
    // When a list of severity rules are provided, severity information will be added to lint issues. Severity rules have the same filtering capability as exclude rules except you are allowed to specify one matcher per severity rule.
    // Only affects out formats that support setting severity information.
    //
    // Default: `[]`
    //
    // **Note:** This function appends passed data to existing values
    withRulesMixin(rules): { severity+: { rules+: if std.isArray(v=rules) then rules else [rules] } },
  },
  withFormatters(formatters): { formatters: formatters },
  // **Note:** This function merges passed data with existing values
  withFormattersMixin(formatters): { formatters+: formatters },
  withIssues(issues): { issues: issues },
  // **Note:** This function merges passed data with existing values
  withIssuesMixin(issues): { issues+: issues },
  withLinters(linters): { linters: linters },
  // **Note:** This function merges passed data with existing values
  withLintersMixin(linters): { linters+: linters },
  // Output configuration options.
  withOutput(output): { output: output },
  // Output configuration options.
  //
  // **Note:** This function merges passed data with existing values
  withOutputMixin(output): { output+: output },
  // Options for analysis running,
  withRun(run): { run: run },
  // Options for analysis running,
  //
  // **Note:** This function merges passed data with existing values
  withRunMixin(run): { run+: run },
  withSeverity(severity): { severity: severity },
  // **Note:** This function merges passed data with existing values
  withSeverityMixin(severity): { severity+: severity },
  // Default: `"2"`
  withVersion(version): { version: version },
}
