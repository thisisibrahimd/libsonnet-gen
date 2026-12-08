{
  jsRules: {
    // Enforces vertical alignment.
    align: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { align+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"arguments"`, `"elements"`, `"members"`, `"parameters"`, `"statements"`
      withOptions(options): { jsRules+: { align+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"arguments"`, `"elements"`, `"members"`, `"parameters"`, `"statements"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { align+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { align+: { severity: severity } } },
    },
    // Requires parentheses around the parameters of arrow function definitions.
    arrowParens: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'arrow-parens'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ban-single-arg-parens"`
      withOptions(options): { jsRules+: { 'arrow-parens'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ban-single-arg-parens"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'arrow-parens'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'arrow-parens'+: { severity: severity } } },
    },
    // Suggests to convert `() => { return x; }` to `() => x`.
    arrowReturnShorthand: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'arrow-return-shorthand'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"multiline"`
      withOptions(options): { jsRules+: { 'arrow-return-shorthand'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"multiline"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'arrow-return-shorthand'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'arrow-return-shorthand'+: { severity: severity } } },
    },
    // Bans the use of specific functions or global methods.
    ban: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapName(f): { jsRules+: { ban+: { options+: { name: std.map(f, super.name) } } } },
        withMessage(message): { jsRules+: { ban+: { options+: { message: message } } } },
        withName(name): { jsRules+: { ban+: { options+: { name: if std.isArray(v=name) then name else [name] } } } },
        // **Note:** This function appends passed data to existing values
        withNameMixin(name): { jsRules+: { ban+: { options+: { name+: if std.isArray(v=name) then name else [name] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { ban+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { ban+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { ban+: { severity: severity } } },
    },
    // Bans the comma operator.
    banCommaOperator: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'ban-comma-operator'+: { severity: severity } } },
    },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    binaryExpressionOperandOrder: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'binary-expression-operand-order'+: { severity: severity } } },
    },
    // Enforces PascalCased class and interface names.
    className: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'class-name'+: { severity: severity } } },
    },
    // Enforces formatting rules for single-line comments.
    commentFormat: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapIgnoreWords(f): { jsRules+: { 'comment-format'+: { options+: { 'ignore-words': std.map(f, super['ignore-words']) } } } },
        withIgnorePattern(ignorePattern): { jsRules+: { 'comment-format'+: { options+: { 'ignore-pattern': ignorePattern } } } },
        withIgnoreWords(ignoreWords): { jsRules+: { 'comment-format'+: { options+: { 'ignore-words': if std.isArray(v=ignoreWords) then ignoreWords else [ignoreWords] } } } },
        // **Note:** This function appends passed data to existing values
        withIgnoreWordsMixin(ignoreWords): { jsRules+: { 'comment-format'+: { options+: { 'ignore-words'+: if std.isArray(v=ignoreWords) then ignoreWords else [ignoreWords] } } } },
      },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-space"`, `"check-lowercase"`, `"check-uppercase"`
      withOptions(options): { jsRules+: { 'comment-format'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-space"`, `"check-lowercase"`, `"check-uppercase"`
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'comment-format'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'comment-format'+: { severity: severity } } },
    },
    // Enforces documentation for important items be filled out.
    completedDocs: {
      // An option value or an array of multiple option values.
      options: {
        classes: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { classes+: { visibilities: visibilities } } } } },
        },
        enumMembers: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { 'enum-members'+: { visibilities: visibilities } } } } },
        },
        enums: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { enums+: { visibilities: visibilities } } } } },
        },
        functions: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { functions+: { visibilities: visibilities } } } } },
        },
        interfaces: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { interfaces+: { visibilities: visibilities } } } } },
        },
        methods: {
          // Allowed values: `"all"`, `"instance"`, `"static"`
          withLocations(locations): { jsRules+: { 'completed-docs'+: { options+: { methods+: { locations: locations } } } } },
          // Allowed values: `"all"`, `"private"`, `"protected"`, `"public"`
          withPrivacies(privacies): { jsRules+: { 'completed-docs'+: { options+: { methods+: { privacies: privacies } } } } },
        },
        namespaces: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { namespaces+: { visibilities: visibilities } } } } },
        },
        properties: {
          // Allowed values: `"all"`, `"instance"`, `"static"`
          withLocations(locations): { jsRules+: { 'completed-docs'+: { options+: { properties+: { locations: locations } } } } },
          // Allowed values: `"all"`, `"private"`, `"protected"`, `"public"`
          withPrivacies(privacies): { jsRules+: { 'completed-docs'+: { options+: { properties+: { privacies: privacies } } } } },
        },
        types: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { types+: { visibilities: visibilities } } } } },
        },
        variables: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { jsRules+: { 'completed-docs'+: { options+: { variables+: { visibilities: visibilities } } } } },
        },
        withClasses(classes): { jsRules+: { 'completed-docs'+: { options+: { classes: classes } } } },
        // **Note:** This function merges passed data with existing values
        withClassesMixin(classes): { jsRules+: { 'completed-docs'+: { options+: { classes+: classes } } } },
        withEnumMembers(enumMembers): { jsRules+: { 'completed-docs'+: { options+: { 'enum-members': enumMembers } } } },
        // **Note:** This function merges passed data with existing values
        withEnumMembersMixin(enumMembers): { jsRules+: { 'completed-docs'+: { options+: { 'enum-members'+: enumMembers } } } },
        withEnums(enums): { jsRules+: { 'completed-docs'+: { options+: { enums: enums } } } },
        // **Note:** This function merges passed data with existing values
        withEnumsMixin(enums): { jsRules+: { 'completed-docs'+: { options+: { enums+: enums } } } },
        withFunctions(functions): { jsRules+: { 'completed-docs'+: { options+: { functions: functions } } } },
        // **Note:** This function merges passed data with existing values
        withFunctionsMixin(functions): { jsRules+: { 'completed-docs'+: { options+: { functions+: functions } } } },
        withInterfaces(interfaces): { jsRules+: { 'completed-docs'+: { options+: { interfaces: interfaces } } } },
        // **Note:** This function merges passed data with existing values
        withInterfacesMixin(interfaces): { jsRules+: { 'completed-docs'+: { options+: { interfaces+: interfaces } } } },
        withMethods(methods): { jsRules+: { 'completed-docs'+: { options+: { methods: methods } } } },
        // **Note:** This function merges passed data with existing values
        withMethodsMixin(methods): { jsRules+: { 'completed-docs'+: { options+: { methods+: methods } } } },
        withNamespaces(namespaces): { jsRules+: { 'completed-docs'+: { options+: { namespaces: namespaces } } } },
        // **Note:** This function merges passed data with existing values
        withNamespacesMixin(namespaces): { jsRules+: { 'completed-docs'+: { options+: { namespaces+: namespaces } } } },
        withProperties(properties): { jsRules+: { 'completed-docs'+: { options+: { properties: properties } } } },
        // **Note:** This function merges passed data with existing values
        withPropertiesMixin(properties): { jsRules+: { 'completed-docs'+: { options+: { properties+: properties } } } },
        withTypes(types): { jsRules+: { 'completed-docs'+: { options+: { types: types } } } },
        // **Note:** This function merges passed data with existing values
        withTypesMixin(types): { jsRules+: { 'completed-docs'+: { options+: { types+: types } } } },
        withVariables(variables): { jsRules+: { 'completed-docs'+: { options+: { variables: variables } } } },
        // **Note:** This function merges passed data with existing values
        withVariablesMixin(variables): { jsRules+: { 'completed-docs'+: { options+: { variables+: variables } } } },
      },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"classes"`, `"enums"`, `"enum-members"`, `"functions"`, `"interfaces"`, `"methods"`, `"namespaces"`, `"properties"`, `"types"`, `"variables"`
      withOptions(options): { jsRules+: { 'completed-docs'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"classes"`, `"enums"`, `"enum-members"`, `"functions"`, `"interfaces"`, `"methods"`, `"namespaces"`, `"properties"`, `"types"`, `"variables"`
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'completed-docs'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'completed-docs'+: { severity: severity } } },
    },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    curly: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { curly+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"as-needed"`, `"ignore-same-line"`
      withOptions(options): { jsRules+: { curly+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"as-needed"`, `"ignore-same-line"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { curly+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { curly+: { severity: severity } } },
    },
    // Enforces a threshold of cyclomatic complexity.
    cyclomaticComplexity: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'cyclomatic-complexity'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'cyclomatic-complexity'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'cyclomatic-complexity'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'cyclomatic-complexity'+: { severity: severity } } },
    },
    // Warns when deprecated APIs are used.
    deprecation: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { deprecation+: { severity: severity } } },
    },
    // Enforces UTF-8 file encoding.
    encoding: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { encoding+: { severity: severity } } },
    },
    // Ensures the file ends with a newline.
    eofline: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { eofline+: { severity: severity } } },
    },
    // Enforces a certain header comment for all files, matched by a regular expression.
    fileHeader: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'file-header'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'file-header'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'file-header'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'file-header'+: { severity: severity } } },
    },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    forin: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { forin+: { severity: severity } } },
    },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    importBlacklist: {
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'import-blacklist'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'import-blacklist'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'import-blacklist'+: { severity: severity } } },
    },
    // Ensures proper spacing between import statement keywords
    importSpacing: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'import-spacing'+: { severity: severity } } },
    },
    // Enforces indentation with tabs or spaces.
    indent: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { indent+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"tabs"`, `"spaces"`
      withOptions(options): { jsRules+: { indent+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"tabs"`, `"spaces"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { indent+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { indent+: { severity: severity } } },
    },
    // Enforces basic format rules for JSDoc comments.
    jsdocFormat: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'jsdoc-format'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-multiline-start"`
      withOptions(options): { jsRules+: { 'jsdoc-format'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-multiline-start"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'jsdoc-format'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'jsdoc-format'+: { severity: severity } } },
    },
    // Only allows labels in sensible locations.
    labelPosition: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'label-position'+: { severity: severity } } },
    },
    // Enforces a consistent linebreak style.
    linebreakStyle: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'linebreak-style'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"LF"`, `"CRLF"`
      withOptions(options): { jsRules+: { 'linebreak-style'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"LF"`, `"CRLF"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'linebreak-style'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'linebreak-style'+: { severity: severity } } },
    },
    // Transforms each element using the function f.
    mapFileNameCasing(f): { jsRules+: { 'file-name-casing': std.map(f, super['file-name-casing']) } },
    // A file may not contain more than the specified number of classes
    maxClassesPerFile: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'max-classes-per-file'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'max-classes-per-file'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'max-classes-per-file'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'max-classes-per-file'+: { severity: severity } } },
    },
    // Requires files to remain under a certain number of lines
    maxFileLineCount: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'max-file-line-count'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'max-file-line-count'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'max-file-line-count'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'max-file-line-count'+: { severity: severity } } },
    },
    // Requires lines to be under a certain max length.
    maxLineLength: {
      // An option value or an array of multiple option values.
      options: {
        withCheckRegex(checkRegex): { jsRules+: { 'max-line-length'+: { options+: { 'check-regex': checkRegex } } } },
        withCheckStrings(checkStrings): { jsRules+: { 'max-line-length'+: { options+: { 'check-strings': checkStrings } } } },
        withIgnorePattern(ignorePattern): { jsRules+: { 'max-line-length'+: { options+: { 'ignore-pattern': ignorePattern } } } },
        withLimit(limit): { jsRules+: { 'max-line-length'+: { options+: { limit: limit } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'max-line-length'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'max-line-length'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'max-line-length'+: { severity: severity } } },
    },
    // Enforces member ordering.
    memberOrdering: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapOrder(f): { jsRules+: { 'member-ordering'+: { options+: { order: std.map(f, super.order) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapOrderByName(name, transformFunc): { jsRules+: { 'member-ordering'+: { options+: { order: [if c.name == name then transformFunc(c) else c for c in super.order] } } } },
        // Helpers to construct a single item of `order`.
        order: {
          // Transforms each element using the function f.
          mapKinds(f): { kinds: std.map(f, super.kinds) },
          withKinds(kinds): { kinds: if std.isArray(v=kinds) then kinds else [kinds] },
          // **Note:** This function appends passed data to existing values
          withKindsMixin(kinds): { kinds+: if std.isArray(v=kinds) then kinds else [kinds] },
          withName(name): { name: name },
        },
        withAlphabetize(alphabetize): { jsRules+: { 'member-ordering'+: { options+: { alphabetize: alphabetize } } } },
        // Allowed values: `"fields-first"`, `"instance-sandwich"`, `"statics-first"`
        withOrder(order): { jsRules+: { 'member-ordering'+: { options+: { order: if std.isArray(v=order) then order else [order] } } } },
        // Allowed values: `"fields-first"`, `"instance-sandwich"`, `"statics-first"`
        //
        // **Note:** This function appends passed data to existing values
        withOrderMixin(order): { jsRules+: { 'member-ordering'+: { options+: { order+: if std.isArray(v=order) then order else [order] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'member-ordering'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'member-ordering'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'member-ordering'+: { severity: severity } } },
    },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    newParens: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'new-parens'+: { severity: severity } } },
    },
    // Enforces blank line before return when not the only line in the block.
    newlineBeforeReturn: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'newline-before-return'+: { severity: severity } } },
    },
    // Requires that chained method calls be broken apart onto separate lines.
    newlinePerChainedCall: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'newline-per-chained-call'+: { severity: severity } } },
    },
    // Disallows use of `arguments.callee`.
    noArg: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-arg'+: { severity: severity } } },
    },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    noAsyncWithoutAwait: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-async-without-await'+: { severity: severity } } },
    },
    // Disallows bitwise operators.
    noBitwise: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-bitwise'+: { severity: severity } } },
    },
    // Disallows any type of assignment in conditionals.
    noConditionalAssignment: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-conditional-assignment'+: { severity: severity } } },
    },
    // Disallows one or more blank lines in a row.
    noConsecutiveBlankLines: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-consecutive-blank-lines'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-consecutive-blank-lines'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-consecutive-blank-lines'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-consecutive-blank-lines'+: { severity: severity } } },
    },
    // Bans the use of specified `console` methods.
    noConsole: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-console'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-console'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-console'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-console'+: { severity: severity } } },
    },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    noConstruct: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-construct'+: { severity: severity } } },
    },
    // Disallows `debugger` statements.
    noDebugger: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-debugger'+: { severity: severity } } },
    },
    // Disallows default exports in ES6-style modules.
    noDefaultExport: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-default-export'+: { severity: severity } } },
    },
    // Disallows multiple import statements from the same module.
    noDuplicateImports: {
      // An option value or an array of multiple option values.
      options: {
        withAllowNamespaceImports(allowNamespaceImports): { jsRules+: { 'no-duplicate-imports'+: { options+: { 'allow-namespace-imports': allowNamespaceImports } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-duplicate-imports'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'no-duplicate-imports'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-duplicate-imports'+: { severity: severity } } },
    },
    // Warns if 'super()' appears twice in a constructor.
    noDuplicateSuper: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-duplicate-super'+: { severity: severity } } },
    },
    // Prevents duplicate cases in switch statements.
    noDuplicateSwitchCase: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-duplicate-switch-case'+: { severity: severity } } },
    },
    // Disallows duplicate variable declarations in the same block scope.
    noDuplicateVariable: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-duplicate-variable'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      withOptions(options): { jsRules+: { 'no-duplicate-variable'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-duplicate-variable'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-duplicate-variable'+: { severity: severity } } },
    },
    // Bans usage of the delete operator with computed key expressions.
    noDynamicDelete: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-dynamic-delete'+: { severity: severity } } },
    },
    // Disallows empty blocks.
    noEmpty: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-empty'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-empty-catch"`, `"allow-empty-functions"`
      withOptions(options): { jsRules+: { 'no-empty'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-empty-catch"`, `"allow-empty-functions"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-empty'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-empty'+: { severity: severity } } },
    },
    // Disallows `eval` function invocations.
    noEval: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-eval'+: { severity: severity } } },
    },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    noForIn: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-for-in'+: { severity: severity } } },
    },
    // Disallows iterating over an array with a for-in loop.
    noForInArray: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-for-in-array'+: { severity: severity } } },
    },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    noImplicitDependencies: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-implicit-dependencies'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"dev"`, `"optional"`
      withOptions(options): { jsRules+: { 'no-implicit-dependencies'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"dev"`, `"optional"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-implicit-dependencies'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-implicit-dependencies'+: { severity: severity } } },
    },
    // Avoid import statements with side-effect.
    noImportSideEffect: {
      // An option value or an array of multiple option values.
      options: {
        withIgnoreModule(ignoreModule): { jsRules+: { 'no-import-side-effect'+: { options+: { 'ignore-module': ignoreModule } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-import-side-effect'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'no-import-side-effect'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-import-side-effect'+: { severity: severity } } },
    },
    // Warns on use of `${` in non-template strings.
    noInvalidTemplateStrings: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-invalid-template-strings'+: { severity: severity } } },
    },
    // Disallows using the `this` keyword outside of classes.
    noInvalidThis: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-invalid-this'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-function-in-method"`
      withOptions(options): { jsRules+: { 'no-invalid-this'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-function-in-method"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-invalid-this'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-invalid-this'+: { severity: severity } } },
    },
    // Disallow irregular whitespace outside of strings and comments
    noIrregularWhitespace: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-irregular-whitespace'+: { severity: severity } } },
    },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    noMagicNumbers: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-magic-numbers'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-magic-numbers'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-magic-numbers'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-magic-numbers'+: { severity: severity } } },
    },
    // Disallows use of the `null` keyword literal.
    noNullKeyword: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-null-keyword'+: { severity: severity } } },
    },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    noNullUndefinedUnion: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-null-undefined-union'+: { severity: severity } } },
    },
    // Disallows reassigning parameters.
    noParameterReassignment: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-parameter-reassignment'+: { severity: severity } } },
    },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    noReference: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-reference'+: { severity: severity } } },
    },
    // Disallows invocation of `require()`.
    noRequireImports: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-require-imports'+: { severity: severity } } },
    },
    // Disallows unnecessary `return await`.
    noReturnAwait: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-return-await'+: { severity: severity } } },
    },
    // Disallows shadowing variable declarations.
    noShadowedVariable: {
      // An option value or an array of multiple option values.
      options: {
        withClass(class): { jsRules+: { 'no-shadowed-variable'+: { options+: { class: class } } } },
        withEnum(enum): { jsRules+: { 'no-shadowed-variable'+: { options+: { enum: enum } } } },
        withFunction(function_): { jsRules+: { 'no-shadowed-variable'+: { options+: { 'function': function_ } } } },
        withImport(import_): { jsRules+: { 'no-shadowed-variable'+: { options+: { 'import': import_ } } } },
        withInterface(interface): { jsRules+: { 'no-shadowed-variable'+: { options+: { interface: interface } } } },
        withNamespace(namespace): { jsRules+: { 'no-shadowed-variable'+: { options+: { namespace: namespace } } } },
        withTypeAlias(typeAlias): { jsRules+: { 'no-shadowed-variable'+: { options+: { typeAlias: typeAlias } } } },
        withTypeParameter(typeParameter): { jsRules+: { 'no-shadowed-variable'+: { options+: { typeParameter: typeParameter } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-shadowed-variable'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'no-shadowed-variable'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-shadowed-variable'+: { severity: severity } } },
    },
    // Forbids array literals to contain missing elements.
    noSparseArrays: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-sparse-arrays'+: { severity: severity } } },
    },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    noStringLiteral: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-string-literal'+: { severity: severity } } },
    },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    noStringThrow: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-string-throw'+: { severity: severity } } },
    },
    // Disallows importing any submodule.
    noSubmoduleImports: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-submodule-imports'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-submodule-imports'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-submodule-imports'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-submodule-imports'+: { severity: severity } } },
    },
    // Disallows falling through case statements.
    noSwitchCaseFallThrough: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-switch-case-fall-through'+: { severity: severity } } },
    },
    // Disallows unnecessary references to `this`.
    noThisAssignment: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapAllowedNames(f): { jsRules+: { 'no-this-assignment'+: { options+: { 'allowed-names': std.map(f, super['allowed-names']) } } } },
        withAllowDestructuring(allowDestructuring): { jsRules+: { 'no-this-assignment'+: { options+: { 'allow-destructuring': allowDestructuring } } } },
        withAllowedNames(allowedNames): { jsRules+: { 'no-this-assignment'+: { options+: { 'allowed-names': if std.isArray(v=allowedNames) then allowedNames else [allowedNames] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowedNamesMixin(allowedNames): { jsRules+: { 'no-this-assignment'+: { options+: { 'allowed-names'+: if std.isArray(v=allowedNames) then allowedNames else [allowedNames] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'no-this-assignment'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'no-this-assignment'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-this-assignment'+: { severity: severity } } },
    },
    // Disallows trailing whitespace at the end of a line.
    noTrailingWhitespace: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-trailing-whitespace'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-comments"`, `"ignore-jsdoc"`, `"ignore-template-strings"`, `"ignore-blank-lines"`
      withOptions(options): { jsRules+: { 'no-trailing-whitespace'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-comments"`, `"ignore-jsdoc"`, `"ignore-template-strings"`, `"ignore-blank-lines"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-trailing-whitespace'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-trailing-whitespace'+: { severity: severity } } },
    },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    noUnnecessaryCallbackWrapper: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-unnecessary-callback-wrapper'+: { severity: severity } } },
    },
    // Disallows classes that are not strictly necessary.
    noUnnecessaryClass: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-unnecessary-class'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-constructor-only"`, `"allow-empty-class"`, `"allow-static-only"`
      withOptions(options): { jsRules+: { 'no-unnecessary-class'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-constructor-only"`, `"allow-empty-class"`, `"allow-static-only"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-unnecessary-class'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-unnecessary-class'+: { severity: severity } } },
    },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    noUnnecessaryInitializer: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-unnecessary-initializer'+: { severity: severity } } },
    },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    noUnsafeFinally: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-unsafe-finally'+: { severity: severity } } },
    },
    // Disallows unused expression statements.
    noUnusedExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-unused-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-fast-null-checks"`, `"allow-new"`, `"allow-tagged-template"`
      withOptions(options): { jsRules+: { 'no-unused-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-fast-null-checks"`, `"allow-new"`, `"allow-tagged-template"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-unused-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-unused-expression'+: { severity: severity } } },
    },
    // Disallows usage of variables before their declaration.
    noUseBeforeDeclare: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-use-before-declare'+: { severity: severity } } },
    },
    // Disallows usage of the `var` keyword.
    noVarKeyword: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-var-keyword'+: { severity: severity } } },
    },
    // Requires expressions of type `void` to appear in statement position.
    noVoidExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'no-void-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-arrow-function-shorthand"`
      withOptions(options): { jsRules+: { 'no-void-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-arrow-function-shorthand"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'no-void-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'no-void-expression'+: { severity: severity } } },
    },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    numberLiteralFormat: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'number-literal-format'+: { severity: severity } } },
    },
    // Enforces consistent object literal property quote style.
    objectLiteralKeyQuotes: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'object-literal-key-quotes'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"as-needed"`, `"consistent"`, `"consistent-as-needed"`
      withOptions(options): { jsRules+: { 'object-literal-key-quotes'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"as-needed"`, `"consistent"`, `"consistent-as-needed"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'object-literal-key-quotes'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'object-literal-key-quotes'+: { severity: severity } } },
    },
    // Enforces use of ES6 object literal shorthand when possible.
    objectLiteralShorthand: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'object-literal-shorthand'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      withOptions(options): { jsRules+: { 'object-literal-shorthand'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'object-literal-shorthand'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'object-literal-shorthand'+: { severity: severity } } },
    },
    // Checks ordering of keys in object literals.
    objectLiteralSortKeys: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'object-literal-sort-keys'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-case"`, `"locale-compare"`, `"match-declaration-order"`, `"shorthand-first"`
      withOptions(options): { jsRules+: { 'object-literal-sort-keys'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-case"`, `"locale-compare"`, `"match-declaration-order"`, `"shorthand-first"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'object-literal-sort-keys'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'object-literal-sort-keys'+: { severity: severity } } },
    },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    oneLine: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'one-line'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-catch"`, `"check-finally"`, `"check-else"`, `"check-open-brace"`, `"check-whitespace"`
      withOptions(options): { jsRules+: { 'one-line'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-catch"`, `"check-finally"`, `"check-else"`, `"check-open-brace"`, `"check-whitespace"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'one-line'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'one-line'+: { severity: severity } } },
    },
    // Disallows multiple variable definitions in the same declaration statement.
    oneVariablePerDeclaration: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'one-variable-per-declaration'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-for-loop"`
      withOptions(options): { jsRules+: { 'one-variable-per-declaration'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-for-loop"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'one-variable-per-declaration'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'one-variable-per-declaration'+: { severity: severity } } },
    },
    // Disallows traditional (non-arrow) function expressions.
    onlyArrowFunctions: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'only-arrow-functions'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`, `"allow-named-functions"`
      withOptions(options): { jsRules+: { 'only-arrow-functions'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`, `"allow-named-functions"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'only-arrow-functions'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'only-arrow-functions'+: { severity: severity } } },
    },
    // Requires that import statements be alphabetized.
    orderedImports: {
      // An option value or an array of multiple option values.
      options: {
        // Helpers to construct a single item of `groups`.
        groups: {
          withMatch(match): { match: match },
          withName(name): { name: name },
          withOrder(order): { order: order },
        },
        // Transforms each element using the function f.
        mapGroups(f): { jsRules+: { 'ordered-imports'+: { options+: { groups: std.map(f, super.groups) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapGroupsByName(name, transformFunc): { jsRules+: { 'ordered-imports'+: { options+: { groups: [if c.name == name then transformFunc(c) else c for c in super.groups] } } } },
        withGroupedImports(groupedImports): { jsRules+: { 'ordered-imports'+: { options+: { 'grouped-imports': groupedImports } } } },
        withGroups(groups): { jsRules+: { 'ordered-imports'+: { options+: { groups: if std.isArray(v=groups) then groups else [groups] } } } },
        // **Note:** This function appends passed data to existing values
        withGroupsMixin(groups): { jsRules+: { 'ordered-imports'+: { options+: { groups+: if std.isArray(v=groups) then groups else [groups] } } } },
        // Allowed values: `"case-insensitive"`, `"case-insensitive-legacy"`, `"lowercase-first"`, `"lowercase-last"`, `"any"`
        withImportSourcesOrder(importSourcesOrder): { jsRules+: { 'ordered-imports'+: { options+: { 'import-sources-order': importSourcesOrder } } } },
        // Allowed values: `"full"`, `"basename"`
        withModuleSourcePath(moduleSourcePath): { jsRules+: { 'ordered-imports'+: { options+: { 'module-source-path': moduleSourcePath } } } },
        // Allowed values: `"case-insensitive"`, `"case-insensitive-legacy"`, `"lowercase-first"`, `"lowercase-last"`, `"any"`
        withNamedImportsOrder(namedImportsOrder): { jsRules+: { 'ordered-imports'+: { options+: { 'named-imports-order': namedImportsOrder } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'ordered-imports'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'ordered-imports'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'ordered-imports'+: { severity: severity } } },
    },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    preferConditionalExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'prefer-conditional-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-else-if"`
      withOptions(options): { jsRules+: { 'prefer-conditional-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-else-if"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'prefer-conditional-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-conditional-expression'+: { severity: severity } } },
    },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    preferConst: {
      // An option value or an array of multiple option values.
      options: {
        // Allowed values: `"all"`, `"any"`
        withDestructuring(destructuring): { jsRules+: { 'prefer-const'+: { options+: { destructuring: destructuring } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'prefer-const'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'prefer-const'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-const'+: { severity: severity } } },
    },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    preferForOf: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-for-of'+: { severity: severity } } },
    },
    // Warns for class methods that do not use 'this'.
    preferFunctionOverMethod: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'prefer-function-over-method'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-public"`, `"allow-protected"`
      withOptions(options): { jsRules+: { 'prefer-function-over-method'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-public"`, `"allow-protected"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'prefer-function-over-method'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-function-over-method'+: { severity: severity } } },
    },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    preferMethodSignature: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-method-signature'+: { severity: severity } } },
    },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    preferObjectSpread: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-object-spread'+: { severity: severity } } },
    },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    preferSwitch: {
      // An option value or an array of multiple option values.
      options: {
        withMinCases(minCases): { jsRules+: { 'prefer-switch'+: { options+: { 'min-cases': minCases } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'prefer-switch'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'prefer-switch'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-switch'+: { severity: severity } } },
    },
    // Prefer a template expression over string literal concatenation.
    preferTemplate: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'prefer-template'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-single-concat"`
      withOptions(options): { jsRules+: { 'prefer-template'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-single-concat"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'prefer-template'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-template'+: { severity: severity } } },
    },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    preferWhile: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'prefer-while'+: { severity: severity } } },
    },
    // Requires any function or method that returns a promise to be marked async.
    promiseFunctionAsync: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'promise-function-async'+: { severity: severity } } },
    },
    // Requires single or double quotes for string literals.
    quotemark: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { quotemark+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"single"`, `"double"`, `"jsx-single"`, `"jsx-double"`, `"avoid-escape"`, `"avoid-template"`
      withOptions(options): { jsRules+: { quotemark+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"single"`, `"double"`, `"jsx-single"`, `"jsx-double"`, `"avoid-escape"`, `"avoid-template"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { quotemark+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { quotemark+: { severity: severity } } },
    },
    // Requires the radix parameter to be specified when calling `parseInt`.
    radix: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { radix+: { severity: severity } } },
    },
    // When adding two variables, operands must both be of type number or of type string.
    restrictPlusOperands: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'restrict-plus-operands'+: { severity: severity } } },
    },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    returnUndefined: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'return-undefined'+: { severity: severity } } },
    },
    // Enforces consistent semicolon usage at the end of every statement.
    semicolon: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { semicolon+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      withOptions(options): { jsRules+: { semicolon+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { semicolon+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { semicolon+: { severity: severity } } },
    },
    // Require or disallow a space before function parenthesis
    spaceBeforeFunctionParen: {
      // An option value or an array of multiple option values.
      options: {
        // Allowed values: `"always"`, `"never"`
        withAnonymous(anonymous): { jsRules+: { 'space-before-function-paren'+: { options+: { anonymous: anonymous } } } },
        // Allowed values: `"always"`, `"never"`
        withAsyncArrow(asyncArrow): { jsRules+: { 'space-before-function-paren'+: { options+: { asyncArrow: asyncArrow } } } },
        // Allowed values: `"always"`, `"never"`
        withConstructor(constructor): { jsRules+: { 'space-before-function-paren'+: { options+: { constructor: constructor } } } },
        // Allowed values: `"always"`, `"never"`
        withMethod(method): { jsRules+: { 'space-before-function-paren'+: { options+: { method: method } } } },
        // Allowed values: `"always"`, `"never"`
        withNamed(named): { jsRules+: { 'space-before-function-paren'+: { options+: { named: named } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'space-before-function-paren'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'space-before-function-paren'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'space-before-function-paren'+: { severity: severity } } },
    },
    // Enforces spaces within parentheses or disallow them.
    spaceWithinParens: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'space-within-parens'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'space-within-parens'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'space-within-parens'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'space-within-parens'+: { severity: severity } } },
    },
    // Require a `default` case in all `switch` statements.
    switchDefault: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'switch-default'+: { severity: severity } } },
    },
    // Checks whether the final clause of a switch statement ends in `break;`.
    switchFinalBreak: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'switch-final-break'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`
      withOptions(options): { jsRules+: { 'switch-final-break'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'switch-final-break'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'switch-final-break'+: { severity: severity } } },
    },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    trailingComma: {
      // An option value or an array of multiple option values.
      options: {
        multiline: {
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withArrays(arrays): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { arrays: arrays } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withExports(exports): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { exports: exports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withFunctions(functions): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { functions: functions } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withImports(imports): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { imports: imports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withObjects(objects): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { objects: objects } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withTypeLiterals(typeLiterals): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: { typeLiterals: typeLiterals } } } } },
        },
        singleline: {
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withArrays(arrays): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { arrays: arrays } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withExports(exports): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { exports: exports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withFunctions(functions): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { functions: functions } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withImports(imports): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { imports: imports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withObjects(objects): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { objects: objects } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withTypeLiterals(typeLiterals): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: { typeLiterals: typeLiterals } } } } },
        },
        // Option to forbid trailing comma after rest
        withEsSpecCompliant(esSpecCompliant): { jsRules+: { 'trailing-comma'+: { options+: { esSpecCompliant: esSpecCompliant } } } },
        // Allowed values: `"always"`, `"never"`
        withMultiline(multiline): { jsRules+: { 'trailing-comma'+: { options+: { multiline: multiline } } } },
        // Allowed values: `"always"`, `"never"`
        //
        // **Note:** This function merges passed data with existing values
        withMultilineMixin(multiline): { jsRules+: { 'trailing-comma'+: { options+: { multiline+: multiline } } } },
        // Allowed values: `"always"`, `"never"`
        withSingleline(singleline): { jsRules+: { 'trailing-comma'+: { options+: { singleline: singleline } } } },
        // Allowed values: `"always"`, `"never"`
        //
        // **Note:** This function merges passed data with existing values
        withSinglelineMixin(singleline): { jsRules+: { 'trailing-comma'+: { options+: { singleline+: singleline } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { jsRules+: { 'trailing-comma'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { jsRules+: { 'trailing-comma'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'trailing-comma'+: { severity: severity } } },
    },
    // Requires `===` and `!==` in place of `==` and `!=`.
    tripleEquals: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'triple-equals'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-check"`, `"allow-undefined-check"`
      withOptions(options): { jsRules+: { 'triple-equals'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-check"`, `"allow-undefined-check"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'triple-equals'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'triple-equals'+: { severity: severity } } },
    },
    // Makes sure result of `typeof` is compared to correct string values
    typeofCompare: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'typeof-compare'+: { severity: severity } } },
    },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    useIsnan: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'use-isnan'+: { severity: severity } } },
    },
    // Checks variable names for various errors.
    variableName: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { 'variable-name'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-format"`, `"require-const-for-all-caps"`, `"allow-leading-underscore"`, `"allow-trailing-underscore"`, `"allow-pascal-case"`, `"allow-snake-case"`, `"ban-keywords"`
      withOptions(options): { jsRules+: { 'variable-name'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-format"`, `"require-const-for-all-caps"`, `"allow-leading-underscore"`, `"allow-trailing-underscore"`, `"allow-pascal-case"`, `"allow-snake-case"`, `"ban-keywords"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { 'variable-name'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { 'variable-name'+: { severity: severity } } },
    },
    // Enforces whitespace style conventions.
    whitespace: {
      // Transforms each element using the function f.
      mapOptions(f): { jsRules+: { whitespace+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-branch"`, `"check-decl"`, `"check-operator"`, `"check-module"`, `"check-separator"`, `"check-rest-spread"`, `"check-type"`, `"check-typecast"`, `"check-type-operator"`, `"check-preblock"`, `"check-postbrace"`
      withOptions(options): { jsRules+: { whitespace+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-branch"`, `"check-decl"`, `"check-operator"`, `"check-module"`, `"check-separator"`, `"check-rest-spread"`, `"check-type"`, `"check-typecast"`, `"check-type-operator"`, `"check-preblock"`, `"check-postbrace"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { jsRules+: { whitespace+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { jsRules+: { whitespace+: { severity: severity } } },
    },
    // Enforces vertical alignment.
    withAlign(align): { jsRules+: { align: align } },
    // Enforces vertical alignment.
    //
    // **Note:** This function merges passed data with existing values
    withAlignMixin(align): { jsRules+: { align+: align } },
    // Requires parentheses around the parameters of arrow function definitions.
    withArrowParens(arrowParens): { jsRules+: { 'arrow-parens': arrowParens } },
    // Requires parentheses around the parameters of arrow function definitions.
    //
    // **Note:** This function merges passed data with existing values
    withArrowParensMixin(arrowParens): { jsRules+: { 'arrow-parens'+: arrowParens } },
    // Suggests to convert `() => { return x; }` to `() => x`.
    withArrowReturnShorthand(arrowReturnShorthand): { jsRules+: { 'arrow-return-shorthand': arrowReturnShorthand } },
    // Suggests to convert `() => { return x; }` to `() => x`.
    //
    // **Note:** This function merges passed data with existing values
    withArrowReturnShorthandMixin(arrowReturnShorthand): { jsRules+: { 'arrow-return-shorthand'+: arrowReturnShorthand } },
    // Bans the use of specific functions or global methods.
    withBan(ban): { jsRules+: { ban: ban } },
    // Bans the comma operator.
    withBanCommaOperator(banCommaOperator): { jsRules+: { 'ban-comma-operator': banCommaOperator } },
    // Bans the comma operator.
    //
    // **Note:** This function merges passed data with existing values
    withBanCommaOperatorMixin(banCommaOperator): { jsRules+: { 'ban-comma-operator'+: banCommaOperator } },
    // Bans the use of specific functions or global methods.
    //
    // **Note:** This function merges passed data with existing values
    withBanMixin(ban): { jsRules+: { ban+: ban } },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    withBinaryExpressionOperandOrder(binaryExpressionOperandOrder): { jsRules+: { 'binary-expression-operand-order': binaryExpressionOperandOrder } },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    //
    // **Note:** This function merges passed data with existing values
    withBinaryExpressionOperandOrderMixin(binaryExpressionOperandOrder): { jsRules+: { 'binary-expression-operand-order'+: binaryExpressionOperandOrder } },
    // Enforces PascalCased class and interface names.
    withClassName(className): { jsRules+: { 'class-name': className } },
    // Enforces PascalCased class and interface names.
    //
    // **Note:** This function merges passed data with existing values
    withClassNameMixin(className): { jsRules+: { 'class-name'+: className } },
    // Enforces formatting rules for single-line comments.
    withCommentFormat(commentFormat): { jsRules+: { 'comment-format': commentFormat } },
    // Enforces formatting rules for single-line comments.
    //
    // **Note:** This function merges passed data with existing values
    withCommentFormatMixin(commentFormat): { jsRules+: { 'comment-format'+: commentFormat } },
    // Enforces documentation for important items be filled out.
    withCompletedDocs(completedDocs): { jsRules+: { 'completed-docs': completedDocs } },
    // Enforces documentation for important items be filled out.
    //
    // **Note:** This function merges passed data with existing values
    withCompletedDocsMixin(completedDocs): { jsRules+: { 'completed-docs'+: completedDocs } },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    withCurly(curly): { jsRules+: { curly: curly } },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    //
    // **Note:** This function merges passed data with existing values
    withCurlyMixin(curly): { jsRules+: { curly+: curly } },
    // Enforces a threshold of cyclomatic complexity.
    withCyclomaticComplexity(cyclomaticComplexity): { jsRules+: { 'cyclomatic-complexity': cyclomaticComplexity } },
    // Enforces a threshold of cyclomatic complexity.
    //
    // **Note:** This function merges passed data with existing values
    withCyclomaticComplexityMixin(cyclomaticComplexity): { jsRules+: { 'cyclomatic-complexity'+: cyclomaticComplexity } },
    // Warns when deprecated APIs are used.
    withDeprecation(deprecation): { jsRules+: { deprecation: deprecation } },
    // Warns when deprecated APIs are used.
    //
    // **Note:** This function merges passed data with existing values
    withDeprecationMixin(deprecation): { jsRules+: { deprecation+: deprecation } },
    // Enforces UTF-8 file encoding.
    withEncoding(encoding): { jsRules+: { encoding: encoding } },
    // Enforces UTF-8 file encoding.
    //
    // **Note:** This function merges passed data with existing values
    withEncodingMixin(encoding): { jsRules+: { encoding+: encoding } },
    // Ensures the file ends with a newline.
    withEofline(eofline): { jsRules+: { eofline: eofline } },
    // Ensures the file ends with a newline.
    //
    // **Note:** This function merges passed data with existing values
    withEoflineMixin(eofline): { jsRules+: { eofline+: eofline } },
    // Enforces a certain header comment for all files, matched by a regular expression.
    withFileHeader(fileHeader): { jsRules+: { 'file-header': fileHeader } },
    // Enforces a certain header comment for all files, matched by a regular expression.
    //
    // **Note:** This function merges passed data with existing values
    withFileHeaderMixin(fileHeader): { jsRules+: { 'file-header'+: fileHeader } },
    // Enforces a consistent file naming convention.
    withFileNameCasing(fileNameCasing): { jsRules+: { 'file-name-casing': if std.isArray(v=fileNameCasing) then fileNameCasing else [fileNameCasing] } },
    // Enforces a consistent file naming convention.
    //
    // **Note:** This function appends passed data to existing values
    withFileNameCasingMixin(fileNameCasing): { jsRules+: { 'file-name-casing'+: if std.isArray(v=fileNameCasing) then fileNameCasing else [fileNameCasing] } },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    withForin(forin): { jsRules+: { forin: forin } },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    //
    // **Note:** This function merges passed data with existing values
    withForinMixin(forin): { jsRules+: { forin+: forin } },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    withImportBlacklist(importBlacklist): { jsRules+: { 'import-blacklist': importBlacklist } },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    //
    // **Note:** This function merges passed data with existing values
    withImportBlacklistMixin(importBlacklist): { jsRules+: { 'import-blacklist'+: importBlacklist } },
    // Ensures proper spacing between import statement keywords
    withImportSpacing(importSpacing): { jsRules+: { 'import-spacing': importSpacing } },
    // Ensures proper spacing between import statement keywords
    //
    // **Note:** This function merges passed data with existing values
    withImportSpacingMixin(importSpacing): { jsRules+: { 'import-spacing'+: importSpacing } },
    // Enforces indentation with tabs or spaces.
    withIndent(indent): { jsRules+: { indent: indent } },
    // Enforces indentation with tabs or spaces.
    //
    // **Note:** This function merges passed data with existing values
    withIndentMixin(indent): { jsRules+: { indent+: indent } },
    // Enforces basic format rules for JSDoc comments.
    withJsdocFormat(jsdocFormat): { jsRules+: { 'jsdoc-format': jsdocFormat } },
    // Enforces basic format rules for JSDoc comments.
    //
    // **Note:** This function merges passed data with existing values
    withJsdocFormatMixin(jsdocFormat): { jsRules+: { 'jsdoc-format'+: jsdocFormat } },
    // Only allows labels in sensible locations.
    withLabelPosition(labelPosition): { jsRules+: { 'label-position': labelPosition } },
    // Only allows labels in sensible locations.
    //
    // **Note:** This function merges passed data with existing values
    withLabelPositionMixin(labelPosition): { jsRules+: { 'label-position'+: labelPosition } },
    // Enforces a consistent linebreak style.
    withLinebreakStyle(linebreakStyle): { jsRules+: { 'linebreak-style': linebreakStyle } },
    // Enforces a consistent linebreak style.
    //
    // **Note:** This function merges passed data with existing values
    withLinebreakStyleMixin(linebreakStyle): { jsRules+: { 'linebreak-style'+: linebreakStyle } },
    // A file may not contain more than the specified number of classes
    withMaxClassesPerFile(maxClassesPerFile): { jsRules+: { 'max-classes-per-file': maxClassesPerFile } },
    // A file may not contain more than the specified number of classes
    //
    // **Note:** This function merges passed data with existing values
    withMaxClassesPerFileMixin(maxClassesPerFile): { jsRules+: { 'max-classes-per-file'+: maxClassesPerFile } },
    // Requires files to remain under a certain number of lines
    withMaxFileLineCount(maxFileLineCount): { jsRules+: { 'max-file-line-count': maxFileLineCount } },
    // Requires files to remain under a certain number of lines
    //
    // **Note:** This function merges passed data with existing values
    withMaxFileLineCountMixin(maxFileLineCount): { jsRules+: { 'max-file-line-count'+: maxFileLineCount } },
    // Requires lines to be under a certain max length.
    withMaxLineLength(maxLineLength): { jsRules+: { 'max-line-length': maxLineLength } },
    // Requires lines to be under a certain max length.
    //
    // **Note:** This function merges passed data with existing values
    withMaxLineLengthMixin(maxLineLength): { jsRules+: { 'max-line-length'+: maxLineLength } },
    // Enforces member ordering.
    withMemberOrdering(memberOrdering): { jsRules+: { 'member-ordering': memberOrdering } },
    // Enforces member ordering.
    //
    // **Note:** This function merges passed data with existing values
    withMemberOrderingMixin(memberOrdering): { jsRules+: { 'member-ordering'+: memberOrdering } },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    withNewParens(newParens): { jsRules+: { 'new-parens': newParens } },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    //
    // **Note:** This function merges passed data with existing values
    withNewParensMixin(newParens): { jsRules+: { 'new-parens'+: newParens } },
    // Enforces blank line before return when not the only line in the block.
    withNewlineBeforeReturn(newlineBeforeReturn): { jsRules+: { 'newline-before-return': newlineBeforeReturn } },
    // Enforces blank line before return when not the only line in the block.
    //
    // **Note:** This function merges passed data with existing values
    withNewlineBeforeReturnMixin(newlineBeforeReturn): { jsRules+: { 'newline-before-return'+: newlineBeforeReturn } },
    // Requires that chained method calls be broken apart onto separate lines.
    withNewlinePerChainedCall(newlinePerChainedCall): { jsRules+: { 'newline-per-chained-call': newlinePerChainedCall } },
    // Requires that chained method calls be broken apart onto separate lines.
    //
    // **Note:** This function merges passed data with existing values
    withNewlinePerChainedCallMixin(newlinePerChainedCall): { jsRules+: { 'newline-per-chained-call'+: newlinePerChainedCall } },
    // Disallows use of `arguments.callee`.
    withNoArg(noArg): { jsRules+: { 'no-arg': noArg } },
    // Disallows use of `arguments.callee`.
    //
    // **Note:** This function merges passed data with existing values
    withNoArgMixin(noArg): { jsRules+: { 'no-arg'+: noArg } },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    withNoAsyncWithoutAwait(noAsyncWithoutAwait): { jsRules+: { 'no-async-without-await': noAsyncWithoutAwait } },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    //
    // **Note:** This function merges passed data with existing values
    withNoAsyncWithoutAwaitMixin(noAsyncWithoutAwait): { jsRules+: { 'no-async-without-await'+: noAsyncWithoutAwait } },
    // Disallows bitwise operators.
    withNoBitwise(noBitwise): { jsRules+: { 'no-bitwise': noBitwise } },
    // Disallows bitwise operators.
    //
    // **Note:** This function merges passed data with existing values
    withNoBitwiseMixin(noBitwise): { jsRules+: { 'no-bitwise'+: noBitwise } },
    // Disallows any type of assignment in conditionals.
    withNoConditionalAssignment(noConditionalAssignment): { jsRules+: { 'no-conditional-assignment': noConditionalAssignment } },
    // Disallows any type of assignment in conditionals.
    //
    // **Note:** This function merges passed data with existing values
    withNoConditionalAssignmentMixin(noConditionalAssignment): { jsRules+: { 'no-conditional-assignment'+: noConditionalAssignment } },
    // Disallows one or more blank lines in a row.
    withNoConsecutiveBlankLines(noConsecutiveBlankLines): { jsRules+: { 'no-consecutive-blank-lines': noConsecutiveBlankLines } },
    // Disallows one or more blank lines in a row.
    //
    // **Note:** This function merges passed data with existing values
    withNoConsecutiveBlankLinesMixin(noConsecutiveBlankLines): { jsRules+: { 'no-consecutive-blank-lines'+: noConsecutiveBlankLines } },
    // Bans the use of specified `console` methods.
    withNoConsole(noConsole): { jsRules+: { 'no-console': noConsole } },
    // Bans the use of specified `console` methods.
    //
    // **Note:** This function merges passed data with existing values
    withNoConsoleMixin(noConsole): { jsRules+: { 'no-console'+: noConsole } },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    withNoConstruct(noConstruct): { jsRules+: { 'no-construct': noConstruct } },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    //
    // **Note:** This function merges passed data with existing values
    withNoConstructMixin(noConstruct): { jsRules+: { 'no-construct'+: noConstruct } },
    // Disallows `debugger` statements.
    withNoDebugger(noDebugger): { jsRules+: { 'no-debugger': noDebugger } },
    // Disallows `debugger` statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoDebuggerMixin(noDebugger): { jsRules+: { 'no-debugger'+: noDebugger } },
    // Disallows default exports in ES6-style modules.
    withNoDefaultExport(noDefaultExport): { jsRules+: { 'no-default-export': noDefaultExport } },
    // Disallows default exports in ES6-style modules.
    //
    // **Note:** This function merges passed data with existing values
    withNoDefaultExportMixin(noDefaultExport): { jsRules+: { 'no-default-export'+: noDefaultExport } },
    // Disallows multiple import statements from the same module.
    withNoDuplicateImports(noDuplicateImports): { jsRules+: { 'no-duplicate-imports': noDuplicateImports } },
    // Disallows multiple import statements from the same module.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateImportsMixin(noDuplicateImports): { jsRules+: { 'no-duplicate-imports'+: noDuplicateImports } },
    // Warns if 'super()' appears twice in a constructor.
    withNoDuplicateSuper(noDuplicateSuper): { jsRules+: { 'no-duplicate-super': noDuplicateSuper } },
    // Warns if 'super()' appears twice in a constructor.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateSuperMixin(noDuplicateSuper): { jsRules+: { 'no-duplicate-super'+: noDuplicateSuper } },
    // Prevents duplicate cases in switch statements.
    withNoDuplicateSwitchCase(noDuplicateSwitchCase): { jsRules+: { 'no-duplicate-switch-case': noDuplicateSwitchCase } },
    // Prevents duplicate cases in switch statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateSwitchCaseMixin(noDuplicateSwitchCase): { jsRules+: { 'no-duplicate-switch-case'+: noDuplicateSwitchCase } },
    // Disallows duplicate variable declarations in the same block scope.
    withNoDuplicateVariable(noDuplicateVariable): { jsRules+: { 'no-duplicate-variable': noDuplicateVariable } },
    // Disallows duplicate variable declarations in the same block scope.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateVariableMixin(noDuplicateVariable): { jsRules+: { 'no-duplicate-variable'+: noDuplicateVariable } },
    // Bans usage of the delete operator with computed key expressions.
    withNoDynamicDelete(noDynamicDelete): { jsRules+: { 'no-dynamic-delete': noDynamicDelete } },
    // Bans usage of the delete operator with computed key expressions.
    //
    // **Note:** This function merges passed data with existing values
    withNoDynamicDeleteMixin(noDynamicDelete): { jsRules+: { 'no-dynamic-delete'+: noDynamicDelete } },
    // Disallows empty blocks.
    withNoEmpty(noEmpty): { jsRules+: { 'no-empty': noEmpty } },
    // Disallows empty blocks.
    //
    // **Note:** This function merges passed data with existing values
    withNoEmptyMixin(noEmpty): { jsRules+: { 'no-empty'+: noEmpty } },
    // Disallows `eval` function invocations.
    withNoEval(noEval): { jsRules+: { 'no-eval': noEval } },
    // Disallows `eval` function invocations.
    //
    // **Note:** This function merges passed data with existing values
    withNoEvalMixin(noEval): { jsRules+: { 'no-eval'+: noEval } },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    withNoForIn(noForIn): { jsRules+: { 'no-for-in': noForIn } },
    // Disallows iterating over an array with a for-in loop.
    withNoForInArray(noForInArray): { jsRules+: { 'no-for-in-array': noForInArray } },
    // Disallows iterating over an array with a for-in loop.
    //
    // **Note:** This function merges passed data with existing values
    withNoForInArrayMixin(noForInArray): { jsRules+: { 'no-for-in-array'+: noForInArray } },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    //
    // **Note:** This function merges passed data with existing values
    withNoForInMixin(noForIn): { jsRules+: { 'no-for-in'+: noForIn } },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    withNoImplicitDependencies(noImplicitDependencies): { jsRules+: { 'no-implicit-dependencies': noImplicitDependencies } },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    //
    // **Note:** This function merges passed data with existing values
    withNoImplicitDependenciesMixin(noImplicitDependencies): { jsRules+: { 'no-implicit-dependencies'+: noImplicitDependencies } },
    // Avoid import statements with side-effect.
    withNoImportSideEffect(noImportSideEffect): { jsRules+: { 'no-import-side-effect': noImportSideEffect } },
    // Avoid import statements with side-effect.
    //
    // **Note:** This function merges passed data with existing values
    withNoImportSideEffectMixin(noImportSideEffect): { jsRules+: { 'no-import-side-effect'+: noImportSideEffect } },
    // Warns on use of `${` in non-template strings.
    withNoInvalidTemplateStrings(noInvalidTemplateStrings): { jsRules+: { 'no-invalid-template-strings': noInvalidTemplateStrings } },
    // Warns on use of `${` in non-template strings.
    //
    // **Note:** This function merges passed data with existing values
    withNoInvalidTemplateStringsMixin(noInvalidTemplateStrings): { jsRules+: { 'no-invalid-template-strings'+: noInvalidTemplateStrings } },
    // Disallows using the `this` keyword outside of classes.
    withNoInvalidThis(noInvalidThis): { jsRules+: { 'no-invalid-this': noInvalidThis } },
    // Disallows using the `this` keyword outside of classes.
    //
    // **Note:** This function merges passed data with existing values
    withNoInvalidThisMixin(noInvalidThis): { jsRules+: { 'no-invalid-this'+: noInvalidThis } },
    // Disallow irregular whitespace outside of strings and comments
    withNoIrregularWhitespace(noIrregularWhitespace): { jsRules+: { 'no-irregular-whitespace': noIrregularWhitespace } },
    // Disallow irregular whitespace outside of strings and comments
    //
    // **Note:** This function merges passed data with existing values
    withNoIrregularWhitespaceMixin(noIrregularWhitespace): { jsRules+: { 'no-irregular-whitespace'+: noIrregularWhitespace } },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    withNoMagicNumbers(noMagicNumbers): { jsRules+: { 'no-magic-numbers': noMagicNumbers } },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    //
    // **Note:** This function merges passed data with existing values
    withNoMagicNumbersMixin(noMagicNumbers): { jsRules+: { 'no-magic-numbers'+: noMagicNumbers } },
    // Disallows use of the `null` keyword literal.
    withNoNullKeyword(noNullKeyword): { jsRules+: { 'no-null-keyword': noNullKeyword } },
    // Disallows use of the `null` keyword literal.
    //
    // **Note:** This function merges passed data with existing values
    withNoNullKeywordMixin(noNullKeyword): { jsRules+: { 'no-null-keyword'+: noNullKeyword } },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    withNoNullUndefinedUnion(noNullUndefinedUnion): { jsRules+: { 'no-null-undefined-union': noNullUndefinedUnion } },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    //
    // **Note:** This function merges passed data with existing values
    withNoNullUndefinedUnionMixin(noNullUndefinedUnion): { jsRules+: { 'no-null-undefined-union'+: noNullUndefinedUnion } },
    // Disallows reassigning parameters.
    withNoParameterReassignment(noParameterReassignment): { jsRules+: { 'no-parameter-reassignment': noParameterReassignment } },
    // Disallows reassigning parameters.
    //
    // **Note:** This function merges passed data with existing values
    withNoParameterReassignmentMixin(noParameterReassignment): { jsRules+: { 'no-parameter-reassignment'+: noParameterReassignment } },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    withNoReference(noReference): { jsRules+: { 'no-reference': noReference } },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    //
    // **Note:** This function merges passed data with existing values
    withNoReferenceMixin(noReference): { jsRules+: { 'no-reference'+: noReference } },
    // Disallows invocation of `require()`.
    withNoRequireImports(noRequireImports): { jsRules+: { 'no-require-imports': noRequireImports } },
    // Disallows invocation of `require()`.
    //
    // **Note:** This function merges passed data with existing values
    withNoRequireImportsMixin(noRequireImports): { jsRules+: { 'no-require-imports'+: noRequireImports } },
    // Disallows unnecessary `return await`.
    withNoReturnAwait(noReturnAwait): { jsRules+: { 'no-return-await': noReturnAwait } },
    // Disallows unnecessary `return await`.
    //
    // **Note:** This function merges passed data with existing values
    withNoReturnAwaitMixin(noReturnAwait): { jsRules+: { 'no-return-await'+: noReturnAwait } },
    // Disallows shadowing variable declarations.
    withNoShadowedVariable(noShadowedVariable): { jsRules+: { 'no-shadowed-variable': noShadowedVariable } },
    // Disallows shadowing variable declarations.
    //
    // **Note:** This function merges passed data with existing values
    withNoShadowedVariableMixin(noShadowedVariable): { jsRules+: { 'no-shadowed-variable'+: noShadowedVariable } },
    // Forbids array literals to contain missing elements.
    withNoSparseArrays(noSparseArrays): { jsRules+: { 'no-sparse-arrays': noSparseArrays } },
    // Forbids array literals to contain missing elements.
    //
    // **Note:** This function merges passed data with existing values
    withNoSparseArraysMixin(noSparseArrays): { jsRules+: { 'no-sparse-arrays'+: noSparseArrays } },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    withNoStringLiteral(noStringLiteral): { jsRules+: { 'no-string-literal': noStringLiteral } },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    //
    // **Note:** This function merges passed data with existing values
    withNoStringLiteralMixin(noStringLiteral): { jsRules+: { 'no-string-literal'+: noStringLiteral } },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    withNoStringThrow(noStringThrow): { jsRules+: { 'no-string-throw': noStringThrow } },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    //
    // **Note:** This function merges passed data with existing values
    withNoStringThrowMixin(noStringThrow): { jsRules+: { 'no-string-throw'+: noStringThrow } },
    // Disallows importing any submodule.
    withNoSubmoduleImports(noSubmoduleImports): { jsRules+: { 'no-submodule-imports': noSubmoduleImports } },
    // Disallows importing any submodule.
    //
    // **Note:** This function merges passed data with existing values
    withNoSubmoduleImportsMixin(noSubmoduleImports): { jsRules+: { 'no-submodule-imports'+: noSubmoduleImports } },
    // Disallows falling through case statements.
    withNoSwitchCaseFallThrough(noSwitchCaseFallThrough): { jsRules+: { 'no-switch-case-fall-through': noSwitchCaseFallThrough } },
    // Disallows falling through case statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoSwitchCaseFallThroughMixin(noSwitchCaseFallThrough): { jsRules+: { 'no-switch-case-fall-through'+: noSwitchCaseFallThrough } },
    // Disallows unnecessary references to `this`.
    withNoThisAssignment(noThisAssignment): { jsRules+: { 'no-this-assignment': noThisAssignment } },
    // Disallows unnecessary references to `this`.
    //
    // **Note:** This function merges passed data with existing values
    withNoThisAssignmentMixin(noThisAssignment): { jsRules+: { 'no-this-assignment'+: noThisAssignment } },
    // Disallows trailing whitespace at the end of a line.
    withNoTrailingWhitespace(noTrailingWhitespace): { jsRules+: { 'no-trailing-whitespace': noTrailingWhitespace } },
    // Disallows trailing whitespace at the end of a line.
    //
    // **Note:** This function merges passed data with existing values
    withNoTrailingWhitespaceMixin(noTrailingWhitespace): { jsRules+: { 'no-trailing-whitespace'+: noTrailingWhitespace } },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    withNoUnnecessaryCallbackWrapper(noUnnecessaryCallbackWrapper): { jsRules+: { 'no-unnecessary-callback-wrapper': noUnnecessaryCallbackWrapper } },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryCallbackWrapperMixin(noUnnecessaryCallbackWrapper): { jsRules+: { 'no-unnecessary-callback-wrapper'+: noUnnecessaryCallbackWrapper } },
    // Disallows classes that are not strictly necessary.
    withNoUnnecessaryClass(noUnnecessaryClass): { jsRules+: { 'no-unnecessary-class': noUnnecessaryClass } },
    // Disallows classes that are not strictly necessary.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryClassMixin(noUnnecessaryClass): { jsRules+: { 'no-unnecessary-class'+: noUnnecessaryClass } },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    withNoUnnecessaryInitializer(noUnnecessaryInitializer): { jsRules+: { 'no-unnecessary-initializer': noUnnecessaryInitializer } },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryInitializerMixin(noUnnecessaryInitializer): { jsRules+: { 'no-unnecessary-initializer'+: noUnnecessaryInitializer } },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    withNoUnsafeFinally(noUnsafeFinally): { jsRules+: { 'no-unsafe-finally': noUnsafeFinally } },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnsafeFinallyMixin(noUnsafeFinally): { jsRules+: { 'no-unsafe-finally'+: noUnsafeFinally } },
    // Disallows unused expression statements.
    withNoUnusedExpression(noUnusedExpression): { jsRules+: { 'no-unused-expression': noUnusedExpression } },
    // Disallows unused expression statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnusedExpressionMixin(noUnusedExpression): { jsRules+: { 'no-unused-expression'+: noUnusedExpression } },
    // Disallows usage of variables before their declaration.
    withNoUseBeforeDeclare(noUseBeforeDeclare): { jsRules+: { 'no-use-before-declare': noUseBeforeDeclare } },
    // Disallows usage of variables before their declaration.
    //
    // **Note:** This function merges passed data with existing values
    withNoUseBeforeDeclareMixin(noUseBeforeDeclare): { jsRules+: { 'no-use-before-declare'+: noUseBeforeDeclare } },
    // Disallows usage of the `var` keyword.
    withNoVarKeyword(noVarKeyword): { jsRules+: { 'no-var-keyword': noVarKeyword } },
    // Disallows usage of the `var` keyword.
    //
    // **Note:** This function merges passed data with existing values
    withNoVarKeywordMixin(noVarKeyword): { jsRules+: { 'no-var-keyword'+: noVarKeyword } },
    // Requires expressions of type `void` to appear in statement position.
    withNoVoidExpression(noVoidExpression): { jsRules+: { 'no-void-expression': noVoidExpression } },
    // Requires expressions of type `void` to appear in statement position.
    //
    // **Note:** This function merges passed data with existing values
    withNoVoidExpressionMixin(noVoidExpression): { jsRules+: { 'no-void-expression'+: noVoidExpression } },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    withNumberLiteralFormat(numberLiteralFormat): { jsRules+: { 'number-literal-format': numberLiteralFormat } },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    //
    // **Note:** This function merges passed data with existing values
    withNumberLiteralFormatMixin(numberLiteralFormat): { jsRules+: { 'number-literal-format'+: numberLiteralFormat } },
    // Enforces consistent object literal property quote style.
    withObjectLiteralKeyQuotes(objectLiteralKeyQuotes): { jsRules+: { 'object-literal-key-quotes': objectLiteralKeyQuotes } },
    // Enforces consistent object literal property quote style.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralKeyQuotesMixin(objectLiteralKeyQuotes): { jsRules+: { 'object-literal-key-quotes'+: objectLiteralKeyQuotes } },
    // Enforces use of ES6 object literal shorthand when possible.
    withObjectLiteralShorthand(objectLiteralShorthand): { jsRules+: { 'object-literal-shorthand': objectLiteralShorthand } },
    // Enforces use of ES6 object literal shorthand when possible.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralShorthandMixin(objectLiteralShorthand): { jsRules+: { 'object-literal-shorthand'+: objectLiteralShorthand } },
    // Checks ordering of keys in object literals.
    withObjectLiteralSortKeys(objectLiteralSortKeys): { jsRules+: { 'object-literal-sort-keys': objectLiteralSortKeys } },
    // Checks ordering of keys in object literals.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralSortKeysMixin(objectLiteralSortKeys): { jsRules+: { 'object-literal-sort-keys'+: objectLiteralSortKeys } },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    withOneLine(oneLine): { jsRules+: { 'one-line': oneLine } },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    //
    // **Note:** This function merges passed data with existing values
    withOneLineMixin(oneLine): { jsRules+: { 'one-line'+: oneLine } },
    // Disallows multiple variable definitions in the same declaration statement.
    withOneVariablePerDeclaration(oneVariablePerDeclaration): { jsRules+: { 'one-variable-per-declaration': oneVariablePerDeclaration } },
    // Disallows multiple variable definitions in the same declaration statement.
    //
    // **Note:** This function merges passed data with existing values
    withOneVariablePerDeclarationMixin(oneVariablePerDeclaration): { jsRules+: { 'one-variable-per-declaration'+: oneVariablePerDeclaration } },
    // Disallows traditional (non-arrow) function expressions.
    withOnlyArrowFunctions(onlyArrowFunctions): { jsRules+: { 'only-arrow-functions': onlyArrowFunctions } },
    // Disallows traditional (non-arrow) function expressions.
    //
    // **Note:** This function merges passed data with existing values
    withOnlyArrowFunctionsMixin(onlyArrowFunctions): { jsRules+: { 'only-arrow-functions'+: onlyArrowFunctions } },
    // Requires that import statements be alphabetized.
    withOrderedImports(orderedImports): { jsRules+: { 'ordered-imports': orderedImports } },
    // Requires that import statements be alphabetized.
    //
    // **Note:** This function merges passed data with existing values
    withOrderedImportsMixin(orderedImports): { jsRules+: { 'ordered-imports'+: orderedImports } },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    withPreferConditionalExpression(preferConditionalExpression): { jsRules+: { 'prefer-conditional-expression': preferConditionalExpression } },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    //
    // **Note:** This function merges passed data with existing values
    withPreferConditionalExpressionMixin(preferConditionalExpression): { jsRules+: { 'prefer-conditional-expression'+: preferConditionalExpression } },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    withPreferConst(preferConst): { jsRules+: { 'prefer-const': preferConst } },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    //
    // **Note:** This function merges passed data with existing values
    withPreferConstMixin(preferConst): { jsRules+: { 'prefer-const'+: preferConst } },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    withPreferForOf(preferForOf): { jsRules+: { 'prefer-for-of': preferForOf } },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    //
    // **Note:** This function merges passed data with existing values
    withPreferForOfMixin(preferForOf): { jsRules+: { 'prefer-for-of'+: preferForOf } },
    // Warns for class methods that do not use 'this'.
    withPreferFunctionOverMethod(preferFunctionOverMethod): { jsRules+: { 'prefer-function-over-method': preferFunctionOverMethod } },
    // Warns for class methods that do not use 'this'.
    //
    // **Note:** This function merges passed data with existing values
    withPreferFunctionOverMethodMixin(preferFunctionOverMethod): { jsRules+: { 'prefer-function-over-method'+: preferFunctionOverMethod } },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    withPreferMethodSignature(preferMethodSignature): { jsRules+: { 'prefer-method-signature': preferMethodSignature } },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    //
    // **Note:** This function merges passed data with existing values
    withPreferMethodSignatureMixin(preferMethodSignature): { jsRules+: { 'prefer-method-signature'+: preferMethodSignature } },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    withPreferObjectSpread(preferObjectSpread): { jsRules+: { 'prefer-object-spread': preferObjectSpread } },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    //
    // **Note:** This function merges passed data with existing values
    withPreferObjectSpreadMixin(preferObjectSpread): { jsRules+: { 'prefer-object-spread'+: preferObjectSpread } },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    withPreferSwitch(preferSwitch): { jsRules+: { 'prefer-switch': preferSwitch } },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    //
    // **Note:** This function merges passed data with existing values
    withPreferSwitchMixin(preferSwitch): { jsRules+: { 'prefer-switch'+: preferSwitch } },
    // Prefer a template expression over string literal concatenation.
    withPreferTemplate(preferTemplate): { jsRules+: { 'prefer-template': preferTemplate } },
    // Prefer a template expression over string literal concatenation.
    //
    // **Note:** This function merges passed data with existing values
    withPreferTemplateMixin(preferTemplate): { jsRules+: { 'prefer-template'+: preferTemplate } },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    withPreferWhile(preferWhile): { jsRules+: { 'prefer-while': preferWhile } },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    //
    // **Note:** This function merges passed data with existing values
    withPreferWhileMixin(preferWhile): { jsRules+: { 'prefer-while'+: preferWhile } },
    // Requires any function or method that returns a promise to be marked async.
    withPromiseFunctionAsync(promiseFunctionAsync): { jsRules+: { 'promise-function-async': promiseFunctionAsync } },
    // Requires any function or method that returns a promise to be marked async.
    //
    // **Note:** This function merges passed data with existing values
    withPromiseFunctionAsyncMixin(promiseFunctionAsync): { jsRules+: { 'promise-function-async'+: promiseFunctionAsync } },
    // Requires single or double quotes for string literals.
    withQuotemark(quotemark): { jsRules+: { quotemark: quotemark } },
    // Requires single or double quotes for string literals.
    //
    // **Note:** This function merges passed data with existing values
    withQuotemarkMixin(quotemark): { jsRules+: { quotemark+: quotemark } },
    // Requires the radix parameter to be specified when calling `parseInt`.
    withRadix(radix): { jsRules+: { radix: radix } },
    // Requires the radix parameter to be specified when calling `parseInt`.
    //
    // **Note:** This function merges passed data with existing values
    withRadixMixin(radix): { jsRules+: { radix+: radix } },
    // When adding two variables, operands must both be of type number or of type string.
    withRestrictPlusOperands(restrictPlusOperands): { jsRules+: { 'restrict-plus-operands': restrictPlusOperands } },
    // When adding two variables, operands must both be of type number or of type string.
    //
    // **Note:** This function merges passed data with existing values
    withRestrictPlusOperandsMixin(restrictPlusOperands): { jsRules+: { 'restrict-plus-operands'+: restrictPlusOperands } },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    withReturnUndefined(returnUndefined): { jsRules+: { 'return-undefined': returnUndefined } },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    //
    // **Note:** This function merges passed data with existing values
    withReturnUndefinedMixin(returnUndefined): { jsRules+: { 'return-undefined'+: returnUndefined } },
    // Enforces consistent semicolon usage at the end of every statement.
    withSemicolon(semicolon): { jsRules+: { semicolon: semicolon } },
    // Enforces consistent semicolon usage at the end of every statement.
    //
    // **Note:** This function merges passed data with existing values
    withSemicolonMixin(semicolon): { jsRules+: { semicolon+: semicolon } },
    // Require or disallow a space before function parenthesis
    withSpaceBeforeFunctionParen(spaceBeforeFunctionParen): { jsRules+: { 'space-before-function-paren': spaceBeforeFunctionParen } },
    // Require or disallow a space before function parenthesis
    //
    // **Note:** This function merges passed data with existing values
    withSpaceBeforeFunctionParenMixin(spaceBeforeFunctionParen): { jsRules+: { 'space-before-function-paren'+: spaceBeforeFunctionParen } },
    // Enforces spaces within parentheses or disallow them.
    withSpaceWithinParens(spaceWithinParens): { jsRules+: { 'space-within-parens': spaceWithinParens } },
    // Enforces spaces within parentheses or disallow them.
    //
    // **Note:** This function merges passed data with existing values
    withSpaceWithinParensMixin(spaceWithinParens): { jsRules+: { 'space-within-parens'+: spaceWithinParens } },
    // Require a `default` case in all `switch` statements.
    withSwitchDefault(switchDefault): { jsRules+: { 'switch-default': switchDefault } },
    // Require a `default` case in all `switch` statements.
    //
    // **Note:** This function merges passed data with existing values
    withSwitchDefaultMixin(switchDefault): { jsRules+: { 'switch-default'+: switchDefault } },
    // Checks whether the final clause of a switch statement ends in `break;`.
    withSwitchFinalBreak(switchFinalBreak): { jsRules+: { 'switch-final-break': switchFinalBreak } },
    // Checks whether the final clause of a switch statement ends in `break;`.
    //
    // **Note:** This function merges passed data with existing values
    withSwitchFinalBreakMixin(switchFinalBreak): { jsRules+: { 'switch-final-break'+: switchFinalBreak } },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    withTrailingComma(trailingComma): { jsRules+: { 'trailing-comma': trailingComma } },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    //
    // **Note:** This function merges passed data with existing values
    withTrailingCommaMixin(trailingComma): { jsRules+: { 'trailing-comma'+: trailingComma } },
    // Requires `===` and `!==` in place of `==` and `!=`.
    withTripleEquals(tripleEquals): { jsRules+: { 'triple-equals': tripleEquals } },
    // Requires `===` and `!==` in place of `==` and `!=`.
    //
    // **Note:** This function merges passed data with existing values
    withTripleEqualsMixin(tripleEquals): { jsRules+: { 'triple-equals'+: tripleEquals } },
    // Makes sure result of `typeof` is compared to correct string values
    withTypeofCompare(typeofCompare): { jsRules+: { 'typeof-compare': typeofCompare } },
    // Makes sure result of `typeof` is compared to correct string values
    //
    // **Note:** This function merges passed data with existing values
    withTypeofCompareMixin(typeofCompare): { jsRules+: { 'typeof-compare'+: typeofCompare } },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    withUseIsnan(useIsnan): { jsRules+: { 'use-isnan': useIsnan } },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    //
    // **Note:** This function merges passed data with existing values
    withUseIsnanMixin(useIsnan): { jsRules+: { 'use-isnan'+: useIsnan } },
    // Checks variable names for various errors.
    withVariableName(variableName): { jsRules+: { 'variable-name': variableName } },
    // Checks variable names for various errors.
    //
    // **Note:** This function merges passed data with existing values
    withVariableNameMixin(variableName): { jsRules+: { 'variable-name'+: variableName } },
    // Enforces whitespace style conventions.
    withWhitespace(whitespace): { jsRules+: { whitespace: whitespace } },
    // Enforces whitespace style conventions.
    //
    // **Note:** This function merges passed data with existing values
    withWhitespaceMixin(whitespace): { jsRules+: { whitespace+: whitespace } },
  },
  // Additional linter options.
  linterOptions: {
    // Transforms each element using the function f.
    mapExclude(f): { linterOptions+: { exclude: std.map(f, super.exclude) } },
    // An array of globs. Any file matching these globs will not be linted. All exclude patterns are relative to the configuration file they were specified in.
    withExclude(exclude): { linterOptions+: { exclude: if std.isArray(v=exclude) then exclude else [exclude] } },
    // An array of globs. Any file matching these globs will not be linted. All exclude patterns are relative to the configuration file they were specified in.
    //
    // **Note:** This function appends passed data to existing values
    withExcludeMixin(exclude): { linterOptions+: { exclude+: if std.isArray(v=exclude) then exclude else [exclude] } },
  },
  // Transforms each element using the function f.
  mapExtends(f): { extends: std.map(f, super.extends) },
  // Transforms each element using the function f.
  mapRulesDirectory(f): { rulesDirectory: std.map(f, super.rulesDirectory) },
  // A map of rules that will be used to lint TypeScript files. These rules apply to `.ts` and `.tsx` files.
  rules: {
    // Enforces function overloads to be consecutive.
    adjacentOverloadSignatures: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'adjacent-overload-signatures'+: { severity: severity } } },
    },
    // Enforces vertical alignment.
    align: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { align+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"arguments"`, `"elements"`, `"members"`, `"parameters"`, `"statements"`
      withOptions(options): { rules+: { align+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"arguments"`, `"elements"`, `"members"`, `"parameters"`, `"statements"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { align+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { align+: { severity: severity } } },
    },
    // Requires using either 'T[]' or 'Array<T>' for arrays.
    arrayType: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'array-type'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"array"`, `"generic"`, `"array-simple"`
      withOptions(options): { rules+: { 'array-type'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"array"`, `"generic"`, `"array-simple"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'array-type'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'array-type'+: { severity: severity } } },
    },
    // Requires parentheses around the parameters of arrow function definitions.
    arrowParens: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'arrow-parens'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ban-single-arg-parens"`
      withOptions(options): { rules+: { 'arrow-parens'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ban-single-arg-parens"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'arrow-parens'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'arrow-parens'+: { severity: severity } } },
    },
    // Suggests to convert `() => { return x; }` to `() => x`.
    arrowReturnShorthand: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'arrow-return-shorthand'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"multiline"`
      withOptions(options): { rules+: { 'arrow-return-shorthand'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"multiline"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'arrow-return-shorthand'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'arrow-return-shorthand'+: { severity: severity } } },
    },
    // Warns for an awaited value that is not a Promise.
    awaitPromise: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'await-promise'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'await-promise'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'await-promise'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'await-promise'+: { severity: severity } } },
    },
    // Bans the use of specific functions or global methods.
    ban: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapName(f): { rules+: { ban+: { options+: { name: std.map(f, super.name) } } } },
        withMessage(message): { rules+: { ban+: { options+: { message: message } } } },
        withName(name): { rules+: { ban+: { options+: { name: if std.isArray(v=name) then name else [name] } } } },
        // **Note:** This function appends passed data to existing values
        withNameMixin(name): { rules+: { ban+: { options+: { name+: if std.isArray(v=name) then name else [name] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { ban+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { ban+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { ban+: { severity: severity } } },
    },
    // Bans the comma operator.
    banCommaOperator: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'ban-comma-operator'+: { severity: severity } } },
    },
    // Bans "// @ts-ignore" comments from being used.
    banTsIgnore: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'ban-ts-ignore'+: { severity: severity } } },
    },
    // Bans specific types from being used. Does not ban the corresponding runtime objects from being used.
    banTypes: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'ban-types'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'ban-types'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'ban-types'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'ban-types'+: { severity: severity } } },
    },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    binaryExpressionOperandOrder: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'binary-expression-operand-order'+: { severity: severity } } },
    },
    // An interface or literal type with just a call signature can be written as a function type.
    callableTypes: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'callable-types'+: { severity: severity } } },
    },
    // Enforces PascalCased class and interface names.
    className: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'class-name'+: { severity: severity } } },
    },
    // Enforces formatting rules for single-line comments.
    commentFormat: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapIgnoreWords(f): { rules+: { 'comment-format'+: { options+: { 'ignore-words': std.map(f, super['ignore-words']) } } } },
        withIgnorePattern(ignorePattern): { rules+: { 'comment-format'+: { options+: { 'ignore-pattern': ignorePattern } } } },
        withIgnoreWords(ignoreWords): { rules+: { 'comment-format'+: { options+: { 'ignore-words': if std.isArray(v=ignoreWords) then ignoreWords else [ignoreWords] } } } },
        // **Note:** This function appends passed data to existing values
        withIgnoreWordsMixin(ignoreWords): { rules+: { 'comment-format'+: { options+: { 'ignore-words'+: if std.isArray(v=ignoreWords) then ignoreWords else [ignoreWords] } } } },
      },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-space"`, `"check-lowercase"`, `"check-uppercase"`
      withOptions(options): { rules+: { 'comment-format'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-space"`, `"check-lowercase"`, `"check-uppercase"`
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'comment-format'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'comment-format'+: { severity: severity } } },
    },
    // Enforces documentation for important items be filled out.
    completedDocs: {
      // An option value or an array of multiple option values.
      options: {
        classes: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { classes+: { visibilities: visibilities } } } } },
        },
        enumMembers: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { 'enum-members'+: { visibilities: visibilities } } } } },
        },
        enums: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { enums+: { visibilities: visibilities } } } } },
        },
        functions: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { functions+: { visibilities: visibilities } } } } },
        },
        interfaces: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { interfaces+: { visibilities: visibilities } } } } },
        },
        methods: {
          // Allowed values: `"all"`, `"instance"`, `"static"`
          withLocations(locations): { rules+: { 'completed-docs'+: { options+: { methods+: { locations: locations } } } } },
          // Allowed values: `"all"`, `"private"`, `"protected"`, `"public"`
          withPrivacies(privacies): { rules+: { 'completed-docs'+: { options+: { methods+: { privacies: privacies } } } } },
        },
        namespaces: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { namespaces+: { visibilities: visibilities } } } } },
        },
        properties: {
          // Allowed values: `"all"`, `"instance"`, `"static"`
          withLocations(locations): { rules+: { 'completed-docs'+: { options+: { properties+: { locations: locations } } } } },
          // Allowed values: `"all"`, `"private"`, `"protected"`, `"public"`
          withPrivacies(privacies): { rules+: { 'completed-docs'+: { options+: { properties+: { privacies: privacies } } } } },
        },
        types: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { types+: { visibilities: visibilities } } } } },
        },
        variables: {
          // Allowed values: `"all"`, `"exported"`, `"internal"`
          withVisibilities(visibilities): { rules+: { 'completed-docs'+: { options+: { variables+: { visibilities: visibilities } } } } },
        },
        withClasses(classes): { rules+: { 'completed-docs'+: { options+: { classes: classes } } } },
        // **Note:** This function merges passed data with existing values
        withClassesMixin(classes): { rules+: { 'completed-docs'+: { options+: { classes+: classes } } } },
        withEnumMembers(enumMembers): { rules+: { 'completed-docs'+: { options+: { 'enum-members': enumMembers } } } },
        // **Note:** This function merges passed data with existing values
        withEnumMembersMixin(enumMembers): { rules+: { 'completed-docs'+: { options+: { 'enum-members'+: enumMembers } } } },
        withEnums(enums): { rules+: { 'completed-docs'+: { options+: { enums: enums } } } },
        // **Note:** This function merges passed data with existing values
        withEnumsMixin(enums): { rules+: { 'completed-docs'+: { options+: { enums+: enums } } } },
        withFunctions(functions): { rules+: { 'completed-docs'+: { options+: { functions: functions } } } },
        // **Note:** This function merges passed data with existing values
        withFunctionsMixin(functions): { rules+: { 'completed-docs'+: { options+: { functions+: functions } } } },
        withInterfaces(interfaces): { rules+: { 'completed-docs'+: { options+: { interfaces: interfaces } } } },
        // **Note:** This function merges passed data with existing values
        withInterfacesMixin(interfaces): { rules+: { 'completed-docs'+: { options+: { interfaces+: interfaces } } } },
        withMethods(methods): { rules+: { 'completed-docs'+: { options+: { methods: methods } } } },
        // **Note:** This function merges passed data with existing values
        withMethodsMixin(methods): { rules+: { 'completed-docs'+: { options+: { methods+: methods } } } },
        withNamespaces(namespaces): { rules+: { 'completed-docs'+: { options+: { namespaces: namespaces } } } },
        // **Note:** This function merges passed data with existing values
        withNamespacesMixin(namespaces): { rules+: { 'completed-docs'+: { options+: { namespaces+: namespaces } } } },
        withProperties(properties): { rules+: { 'completed-docs'+: { options+: { properties: properties } } } },
        // **Note:** This function merges passed data with existing values
        withPropertiesMixin(properties): { rules+: { 'completed-docs'+: { options+: { properties+: properties } } } },
        withTypes(types): { rules+: { 'completed-docs'+: { options+: { types: types } } } },
        // **Note:** This function merges passed data with existing values
        withTypesMixin(types): { rules+: { 'completed-docs'+: { options+: { types+: types } } } },
        withVariables(variables): { rules+: { 'completed-docs'+: { options+: { variables: variables } } } },
        // **Note:** This function merges passed data with existing values
        withVariablesMixin(variables): { rules+: { 'completed-docs'+: { options+: { variables+: variables } } } },
      },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"classes"`, `"enums"`, `"enum-members"`, `"functions"`, `"interfaces"`, `"methods"`, `"namespaces"`, `"properties"`, `"types"`, `"variables"`
      withOptions(options): { rules+: { 'completed-docs'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"classes"`, `"enums"`, `"enum-members"`, `"functions"`, `"interfaces"`, `"methods"`, `"namespaces"`, `"properties"`, `"types"`, `"variables"`
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'completed-docs'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'completed-docs'+: { severity: severity } } },
    },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    curly: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { curly+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"as-needed"`, `"ignore-same-line"`
      withOptions(options): { rules+: { curly+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"as-needed"`, `"ignore-same-line"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { curly+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { curly+: { severity: severity } } },
    },
    // Enforces a threshold of cyclomatic complexity.
    cyclomaticComplexity: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'cyclomatic-complexity'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'cyclomatic-complexity'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'cyclomatic-complexity'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'cyclomatic-complexity'+: { severity: severity } } },
    },
    // Warns when deprecated APIs are used.
    deprecation: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { deprecation+: { severity: severity } } },
    },
    // Enforces UTF-8 file encoding.
    encoding: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { encoding+: { severity: severity } } },
    },
    // Ensures the file ends with a newline.
    eofline: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { eofline+: { severity: severity } } },
    },
    // Enforces a certain header comment for all files, matched by a regular expression.
    fileHeader: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'file-header'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'file-header'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'file-header'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'file-header'+: { severity: severity } } },
    },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    forin: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { forin+: { severity: severity } } },
    },
    // Prevents using the built-in Function constructor.
    functionConstructor: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'function-constructor'+: { severity: severity } } },
    },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    importBlacklist: {
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'import-blacklist'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'import-blacklist'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'import-blacklist'+: { severity: severity } } },
    },
    // Ensures proper spacing between import statement keywords
    importSpacing: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'import-spacing'+: { severity: severity } } },
    },
    // Enforces indentation with tabs or spaces.
    indent: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { indent+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"tabs"`, `"spaces"`
      withOptions(options): { rules+: { indent+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"tabs"`, `"spaces"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { indent+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { indent+: { severity: severity } } },
    },
    // Requires interface names to begin with a capital 'I'
    interfaceName: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'interface-name'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always-prefix"`, `"never-prefix"`
      withOptions(options): { rules+: { 'interface-name'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always-prefix"`, `"never-prefix"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'interface-name'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'interface-name'+: { severity: severity } } },
    },
    // Prefer an interface declaration over a type literal (`type T = { ... }`)
    interfaceOverTypeLiteral: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'interface-over-type-literal'+: { severity: severity } } },
    },
    // Enforces basic format rules for JSDoc comments.
    jsdocFormat: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'jsdoc-format'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-multiline-start"`
      withOptions(options): { rules+: { 'jsdoc-format'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-multiline-start"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'jsdoc-format'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'jsdoc-format'+: { severity: severity } } },
    },
    // Only allows labels in sensible locations.
    labelPosition: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'label-position'+: { severity: severity } } },
    },
    // Enforces a consistent linebreak style.
    linebreakStyle: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'linebreak-style'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"LF"`, `"CRLF"`
      withOptions(options): { rules+: { 'linebreak-style'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"LF"`, `"CRLF"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'linebreak-style'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'linebreak-style'+: { severity: severity } } },
    },
    // Transforms each element using the function f.
    mapFileNameCasing(f): { rules+: { 'file-name-casing': std.map(f, super['file-name-casing']) } },
    // Requires that a default import have the same name as the declaration it imports.
    // Does nothing for anonymous default exports.
    matchDefaultExportName: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'match-default-export-name'+: { severity: severity } } },
    },
    // A file may not contain more than the specified number of classes
    maxClassesPerFile: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'max-classes-per-file'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'max-classes-per-file'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'max-classes-per-file'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'max-classes-per-file'+: { severity: severity } } },
    },
    // Requires files to remain under a certain number of lines
    maxFileLineCount: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'max-file-line-count'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'max-file-line-count'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'max-file-line-count'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'max-file-line-count'+: { severity: severity } } },
    },
    // Requires lines to be under a certain max length.
    maxLineLength: {
      // An option value or an array of multiple option values.
      options: {
        withCheckRegex(checkRegex): { rules+: { 'max-line-length'+: { options+: { 'check-regex': checkRegex } } } },
        withCheckStrings(checkStrings): { rules+: { 'max-line-length'+: { options+: { 'check-strings': checkStrings } } } },
        withIgnorePattern(ignorePattern): { rules+: { 'max-line-length'+: { options+: { 'ignore-pattern': ignorePattern } } } },
        withLimit(limit): { rules+: { 'max-line-length'+: { options+: { limit: limit } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'max-line-length'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'max-line-length'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'max-line-length'+: { severity: severity } } },
    },
    // Requires explicit visibility declarations for class members.
    memberAccess: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'member-access'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"no-public"`, `"check-accessor"`, `"check-constructor"`, `"check-parameter-property"`
      withOptions(options): { rules+: { 'member-access'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"no-public"`, `"check-accessor"`, `"check-constructor"`, `"check-parameter-property"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'member-access'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'member-access'+: { severity: severity } } },
    },
    // Enforces member ordering.
    memberOrdering: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapOrder(f): { rules+: { 'member-ordering'+: { options+: { order: std.map(f, super.order) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapOrderByName(name, transformFunc): { rules+: { 'member-ordering'+: { options+: { order: [if c.name == name then transformFunc(c) else c for c in super.order] } } } },
        // Helpers to construct a single item of `order`.
        order: {
          // Transforms each element using the function f.
          mapKinds(f): { kinds: std.map(f, super.kinds) },
          withKinds(kinds): { kinds: if std.isArray(v=kinds) then kinds else [kinds] },
          // **Note:** This function appends passed data to existing values
          withKindsMixin(kinds): { kinds+: if std.isArray(v=kinds) then kinds else [kinds] },
          withName(name): { name: name },
        },
        withAlphabetize(alphabetize): { rules+: { 'member-ordering'+: { options+: { alphabetize: alphabetize } } } },
        // Allowed values: `"fields-first"`, `"instance-sandwich"`, `"statics-first"`
        withOrder(order): { rules+: { 'member-ordering'+: { options+: { order: if std.isArray(v=order) then order else [order] } } } },
        // Allowed values: `"fields-first"`, `"instance-sandwich"`, `"statics-first"`
        //
        // **Note:** This function appends passed data to existing values
        withOrderMixin(order): { rules+: { 'member-ordering'+: { options+: { order+: if std.isArray(v=order) then order else [order] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'member-ordering'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'member-ordering'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'member-ordering'+: { severity: severity } } },
    },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    newParens: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'new-parens'+: { severity: severity } } },
    },
    // Enforces blank line before return when not the only line in the block.
    newlineBeforeReturn: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'newline-before-return'+: { severity: severity } } },
    },
    // Requires that chained method calls be broken apart onto separate lines.
    newlinePerChainedCall: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'newline-per-chained-call'+: { severity: severity } } },
    },
    // Requires the use of `as Type` for type assertions instead of `<Type>`.
    noAngleBracketTypeAssertion: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-angle-bracket-type-assertion'+: { severity: severity } } },
    },
    // Disallows usages of `any` as a type declaration.
    noAny: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-any'+: { severity: severity } } },
    },
    // Disallows use of `arguments.callee`.
    noArg: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-arg'+: { severity: severity } } },
    },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    noAsyncWithoutAwait: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-async-without-await'+: { severity: severity } } },
    },
    // Disallows bitwise operators.
    noBitwise: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-bitwise'+: { severity: severity } } },
    },
    // Warns on comparison to a boolean literal, as in `x === true`.
    noBooleanLiteralCompare: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-boolean-literal-compare'+: { severity: severity } } },
    },
    // Disallows any type of assignment in conditionals.
    noConditionalAssignment: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-conditional-assignment'+: { severity: severity } } },
    },
    // Disallows one or more blank lines in a row.
    noConsecutiveBlankLines: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-consecutive-blank-lines'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-consecutive-blank-lines'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-consecutive-blank-lines'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-consecutive-blank-lines'+: { severity: severity } } },
    },
    // Bans the use of specified `console` methods.
    noConsole: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-console'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-console'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-console'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-console'+: { severity: severity } } },
    },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    noConstruct: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-construct'+: { severity: severity } } },
    },
    // Disallows `debugger` statements.
    noDebugger: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-debugger'+: { severity: severity } } },
    },
    // Disallows default exports in ES6-style modules.
    noDefaultExport: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-default-export'+: { severity: severity } } },
    },
    // Disallows multiple import statements from the same module.
    noDuplicateImports: {
      // An option value or an array of multiple option values.
      options: {
        withAllowNamespaceImports(allowNamespaceImports): { rules+: { 'no-duplicate-imports'+: { options+: { 'allow-namespace-imports': allowNamespaceImports } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-duplicate-imports'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'no-duplicate-imports'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-duplicate-imports'+: { severity: severity } } },
    },
    // Warns if 'super()' appears twice in a constructor.
    noDuplicateSuper: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-duplicate-super'+: { severity: severity } } },
    },
    // Prevents duplicate cases in switch statements.
    noDuplicateSwitchCase: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-duplicate-switch-case'+: { severity: severity } } },
    },
    // Disallows duplicate variable declarations in the same block scope.
    noDuplicateVariable: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-duplicate-variable'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      withOptions(options): { rules+: { 'no-duplicate-variable'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-duplicate-variable'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-duplicate-variable'+: { severity: severity } } },
    },
    // Bans usage of the delete operator with computed key expressions.
    noDynamicDelete: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-dynamic-delete'+: { severity: severity } } },
    },
    // Disallows empty blocks.
    noEmpty: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-empty'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-empty-catch"`, `"allow-empty-functions"`
      withOptions(options): { rules+: { 'no-empty'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-empty-catch"`, `"allow-empty-functions"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-empty'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-empty'+: { severity: severity } } },
    },
    // Forbids empty interfaces.
    noEmptyInterface: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-empty-interface'+: { severity: severity } } },
    },
    // Disallows `eval` function invocations.
    noEval: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-eval'+: { severity: severity } } },
    },
    // Promises returned by functions must be handled appropriately.
    noFloatingPromises: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-floating-promises'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-floating-promises'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-floating-promises'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-floating-promises'+: { severity: severity } } },
    },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    noForIn: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-for-in'+: { severity: severity } } },
    },
    // Disallows iterating over an array with a for-in loop.
    noForInArray: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-for-in-array'+: { severity: severity } } },
    },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    noImplicitDependencies: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-implicit-dependencies'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"dev"`, `"optional"`
      withOptions(options): { rules+: { 'no-implicit-dependencies'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"dev"`, `"optional"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-implicit-dependencies'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-implicit-dependencies'+: { severity: severity } } },
    },
    // Avoid import statements with side-effect.
    noImportSideEffect: {
      // An option value or an array of multiple option values.
      options: {
        withIgnoreModule(ignoreModule): { rules+: { 'no-import-side-effect'+: { options+: { 'ignore-module': ignoreModule } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-import-side-effect'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'no-import-side-effect'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-import-side-effect'+: { severity: severity } } },
    },
    // Disallows explicit type declarations for variables or parameters initialized to a number, string, or boolean.
    noInferrableTypes: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-inferrable-types'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-params"`, `"ignore-properties"`
      withOptions(options): { rules+: { 'no-inferrable-types'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-params"`, `"ignore-properties"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-inferrable-types'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-inferrable-types'+: { severity: severity } } },
    },
    // Disallow type inference of {} (empty object type) at function and constructor call sites
    noInferredEmptyObjectType: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-inferred-empty-object-type'+: { severity: severity } } },
    },
    // Disallows internal `module`
    noInternalModule: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-internal-module'+: { severity: severity } } },
    },
    // Warns on use of `${` in non-template strings.
    noInvalidTemplateStrings: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-invalid-template-strings'+: { severity: severity } } },
    },
    // Disallows using the `this` keyword outside of classes.
    noInvalidThis: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-invalid-this'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-function-in-method"`
      withOptions(options): { rules+: { 'no-invalid-this'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-function-in-method"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-invalid-this'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-invalid-this'+: { severity: severity } } },
    },
    // Disallow irregular whitespace outside of strings and comments
    noIrregularWhitespace: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-irregular-whitespace'+: { severity: severity } } },
    },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    noMagicNumbers: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-magic-numbers'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-magic-numbers'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-magic-numbers'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-magic-numbers'+: { severity: severity } } },
    },
    // Disallows mergeable namespaces in the same file.
    noMergeableNamespace: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-mergeable-namespace'+: { severity: severity } } },
    },
    // Warns on apparent attempts to define constructors for interfaces or `new` for classes.
    noMisusedNew: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-misused-new'+: { severity: severity } } },
    },
    // Disallows use of internal `module`s and `namespace`s.
    noNamespace: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-namespace'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`
      withOptions(options): { rules+: { 'no-namespace'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-namespace'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-namespace'+: { severity: severity } } },
    },
    // Disallows non-null assertions.
    noNonNullAssertion: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-non-null-assertion'+: { severity: severity } } },
    },
    // Disallows use of the `null` keyword literal.
    noNullKeyword: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-null-keyword'+: { severity: severity } } },
    },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    noNullUndefinedUnion: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-null-undefined-union'+: { severity: severity } } },
    },
    // Forbids an object literal to appear in a type assertion expression.
    // Casting to `any` is still allowed.
    noObjectLiteralTypeAssertion: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-object-literal-type-assertion'+: { severity: severity } } },
    },
    // Disallows parameter properties in class constructors.
    noParameterProperties: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-parameter-properties'+: { severity: severity } } },
    },
    // Disallows reassigning parameters.
    noParameterReassignment: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-parameter-reassignment'+: { severity: severity } } },
    },
    // Forbids JSDoc which duplicates TypeScript functionality.
    noRedundantJsdoc: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-redundant-jsdoc'+: { severity: severity } } },
    },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    noReference: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-reference'+: { severity: severity } } },
    },
    // Don't `<reference types="foo" />` if you import `foo` anyway.
    noReferenceImport: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-reference-import'+: { severity: severity } } },
    },
    // Disallows invocation of `require()`.
    noRequireImports: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-require-imports'+: { severity: severity } } },
    },
    // Disallows unnecessary `return await`.
    noReturnAwait: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-return-await'+: { severity: severity } } },
    },
    // Disallows shadowing variable declarations.
    noShadowedVariable: {
      // An option value or an array of multiple option values.
      options: {
        withClass(class): { rules+: { 'no-shadowed-variable'+: { options+: { class: class } } } },
        withEnum(enum): { rules+: { 'no-shadowed-variable'+: { options+: { enum: enum } } } },
        withFunction(function_): { rules+: { 'no-shadowed-variable'+: { options+: { 'function': function_ } } } },
        withImport(import_): { rules+: { 'no-shadowed-variable'+: { options+: { 'import': import_ } } } },
        withInterface(interface): { rules+: { 'no-shadowed-variable'+: { options+: { interface: interface } } } },
        withNamespace(namespace): { rules+: { 'no-shadowed-variable'+: { options+: { namespace: namespace } } } },
        withTypeAlias(typeAlias): { rules+: { 'no-shadowed-variable'+: { options+: { typeAlias: typeAlias } } } },
        withTypeParameter(typeParameter): { rules+: { 'no-shadowed-variable'+: { options+: { typeParameter: typeParameter } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-shadowed-variable'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'no-shadowed-variable'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-shadowed-variable'+: { severity: severity } } },
    },
    // Forbids array literals to contain missing elements.
    noSparseArrays: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-sparse-arrays'+: { severity: severity } } },
    },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    noStringLiteral: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-string-literal'+: { severity: severity } } },
    },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    noStringThrow: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-string-throw'+: { severity: severity } } },
    },
    // Disallows importing any submodule.
    noSubmoduleImports: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-submodule-imports'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-submodule-imports'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-submodule-imports'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-submodule-imports'+: { severity: severity } } },
    },
    // Disallows falling through case statements.
    noSwitchCaseFallThrough: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-switch-case-fall-through'+: { severity: severity } } },
    },
    // Disallows unnecessary references to `this`.
    noThisAssignment: {
      // An option value or an array of multiple option values.
      options: {
        // Transforms each element using the function f.
        mapAllowedNames(f): { rules+: { 'no-this-assignment'+: { options+: { 'allowed-names': std.map(f, super['allowed-names']) } } } },
        withAllowDestructuring(allowDestructuring): { rules+: { 'no-this-assignment'+: { options+: { 'allow-destructuring': allowDestructuring } } } },
        withAllowedNames(allowedNames): { rules+: { 'no-this-assignment'+: { options+: { 'allowed-names': if std.isArray(v=allowedNames) then allowedNames else [allowedNames] } } } },
        // **Note:** This function appends passed data to existing values
        withAllowedNamesMixin(allowedNames): { rules+: { 'no-this-assignment'+: { options+: { 'allowed-names'+: if std.isArray(v=allowedNames) then allowedNames else [allowedNames] } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-this-assignment'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'no-this-assignment'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-this-assignment'+: { severity: severity } } },
    },
    // Disallows trailing whitespace at the end of a line.
    noTrailingWhitespace: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-trailing-whitespace'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-comments"`, `"ignore-jsdoc"`, `"ignore-template-strings"`, `"ignore-blank-lines"`
      withOptions(options): { rules+: { 'no-trailing-whitespace'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-comments"`, `"ignore-jsdoc"`, `"ignore-template-strings"`, `"ignore-blank-lines"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-trailing-whitespace'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-trailing-whitespace'+: { severity: severity } } },
    },
    // Warns when a method is used as outside of a method call.
    noUnboundMethod: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-unbound-method'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-static"`
      withOptions(options): { rules+: { 'no-unbound-method'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-static"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-unbound-method'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unbound-method'+: { severity: severity } } },
    },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    noUnnecessaryCallbackWrapper: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unnecessary-callback-wrapper'+: { severity: severity } } },
    },
    // Disallows classes that are not strictly necessary.
    noUnnecessaryClass: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-unnecessary-class'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-constructor-only"`, `"allow-empty-class"`, `"allow-static-only"`
      withOptions(options): { rules+: { 'no-unnecessary-class'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-constructor-only"`, `"allow-empty-class"`, `"allow-static-only"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-unnecessary-class'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unnecessary-class'+: { severity: severity } } },
    },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    noUnnecessaryInitializer: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unnecessary-initializer'+: { severity: severity } } },
    },
    // Warns when a namespace qualifier (`A.x`) is unnecessary.
    noUnnecessaryQualifier: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unnecessary-qualifier'+: { severity: severity } } },
    },
    // Warns if a type assertion does not change the type of an expression.
    noUnnecessaryTypeAssertion: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-unnecessary-type-assertion'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'no-unnecessary-type-assertion'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-unnecessary-type-assertion'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unnecessary-type-assertion'+: { severity: severity } } },
    },
    // Warns when using an expression of type 'any' in a dynamic way.
    // Uses are only allowed if they would work for `{} | null | undefined`.
    // Type casts and tests are allowed.
    // Expressions that work on all values (such as `"" + x`) are allowed.
    noUnsafeAny: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unsafe-any'+: { severity: severity } } },
    },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    noUnsafeFinally: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unsafe-finally'+: { severity: severity } } },
    },
    // Disallows unused expression statements.
    noUnusedExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-unused-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-fast-null-checks"`, `"allow-new"`, `"allow-tagged-template"`
      withOptions(options): { rules+: { 'no-unused-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-fast-null-checks"`, `"allow-new"`, `"allow-tagged-template"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-unused-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unused-expression'+: { severity: severity } } },
    },
    // Disallows unused imports, variables, functions and private class members. Similar to tsc's --noUnusedParameters and --noUnusedLocals options, but does not interrupt code compilation.
    noUnusedVariable: {
      // An option value or an array of multiple option values.
      options: {
        withIgnorePattern(ignorePattern): { rules+: { 'no-unused-variable'+: { options+: { 'ignore-pattern': ignorePattern } } } },
      },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      withOptions(options): { rules+: { 'no-unused-variable'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-parameters"`
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'no-unused-variable'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-unused-variable'+: { severity: severity } } },
    },
    // Disallows usage of variables before their declaration.
    noUseBeforeDeclare: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-use-before-declare'+: { severity: severity } } },
    },
    // Disallows usage of the `var` keyword.
    noVarKeyword: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-var-keyword'+: { severity: severity } } },
    },
    // Disallows the use of require statements except in import statements.
    noVarRequires: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-var-requires'+: { severity: severity } } },
    },
    // Requires expressions of type `void` to appear in statement position.
    noVoidExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'no-void-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-arrow-function-shorthand"`
      withOptions(options): { rules+: { 'no-void-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-arrow-function-shorthand"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'no-void-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'no-void-expression'+: { severity: severity } } },
    },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    numberLiteralFormat: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'number-literal-format'+: { severity: severity } } },
    },
    // Enforces consistent object literal property quote style.
    objectLiteralKeyQuotes: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'object-literal-key-quotes'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"as-needed"`, `"consistent"`, `"consistent-as-needed"`
      withOptions(options): { rules+: { 'object-literal-key-quotes'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"as-needed"`, `"consistent"`, `"consistent-as-needed"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'object-literal-key-quotes'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'object-literal-key-quotes'+: { severity: severity } } },
    },
    // Enforces use of ES6 object literal shorthand when possible.
    objectLiteralShorthand: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'object-literal-shorthand'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      withOptions(options): { rules+: { 'object-literal-shorthand'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'object-literal-shorthand'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'object-literal-shorthand'+: { severity: severity } } },
    },
    // Checks ordering of keys in object literals.
    objectLiteralSortKeys: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'object-literal-sort-keys'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-case"`, `"locale-compare"`, `"match-declaration-order"`, `"shorthand-first"`
      withOptions(options): { rules+: { 'object-literal-sort-keys'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-case"`, `"locale-compare"`, `"match-declaration-order"`, `"shorthand-first"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'object-literal-sort-keys'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'object-literal-sort-keys'+: { severity: severity } } },
    },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    oneLine: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'one-line'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-catch"`, `"check-finally"`, `"check-else"`, `"check-open-brace"`, `"check-whitespace"`
      withOptions(options): { rules+: { 'one-line'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-catch"`, `"check-finally"`, `"check-else"`, `"check-open-brace"`, `"check-whitespace"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'one-line'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'one-line'+: { severity: severity } } },
    },
    // Disallows multiple variable definitions in the same declaration statement.
    oneVariablePerDeclaration: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'one-variable-per-declaration'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-for-loop"`
      withOptions(options): { rules+: { 'one-variable-per-declaration'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"ignore-for-loop"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'one-variable-per-declaration'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'one-variable-per-declaration'+: { severity: severity } } },
    },
    // Disallows traditional (non-arrow) function expressions.
    onlyArrowFunctions: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'only-arrow-functions'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`, `"allow-named-functions"`
      withOptions(options): { rules+: { 'only-arrow-functions'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-declarations"`, `"allow-named-functions"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'only-arrow-functions'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'only-arrow-functions'+: { severity: severity } } },
    },
    // Requires that import statements be alphabetized.
    orderedImports: {
      // An option value or an array of multiple option values.
      options: {
        // Helpers to construct a single item of `groups`.
        groups: {
          withMatch(match): { match: match },
          withName(name): { name: name },
          withOrder(order): { order: order },
        },
        // Transforms each element using the function f.
        mapGroups(f): { rules+: { 'ordered-imports'+: { options+: { groups: std.map(f, super.groups) } } } },
        // Transforms the element whose `name` matches using transformFunc.
        mapGroupsByName(name, transformFunc): { rules+: { 'ordered-imports'+: { options+: { groups: [if c.name == name then transformFunc(c) else c for c in super.groups] } } } },
        withGroupedImports(groupedImports): { rules+: { 'ordered-imports'+: { options+: { 'grouped-imports': groupedImports } } } },
        withGroups(groups): { rules+: { 'ordered-imports'+: { options+: { groups: if std.isArray(v=groups) then groups else [groups] } } } },
        // **Note:** This function appends passed data to existing values
        withGroupsMixin(groups): { rules+: { 'ordered-imports'+: { options+: { groups+: if std.isArray(v=groups) then groups else [groups] } } } },
        // Allowed values: `"case-insensitive"`, `"case-insensitive-legacy"`, `"lowercase-first"`, `"lowercase-last"`, `"any"`
        withImportSourcesOrder(importSourcesOrder): { rules+: { 'ordered-imports'+: { options+: { 'import-sources-order': importSourcesOrder } } } },
        // Allowed values: `"full"`, `"basename"`
        withModuleSourcePath(moduleSourcePath): { rules+: { 'ordered-imports'+: { options+: { 'module-source-path': moduleSourcePath } } } },
        // Allowed values: `"case-insensitive"`, `"case-insensitive-legacy"`, `"lowercase-first"`, `"lowercase-last"`, `"any"`
        withNamedImportsOrder(namedImportsOrder): { rules+: { 'ordered-imports'+: { options+: { 'named-imports-order': namedImportsOrder } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'ordered-imports'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'ordered-imports'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'ordered-imports'+: { severity: severity } } },
    },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    preferConditionalExpression: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'prefer-conditional-expression'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-else-if"`
      withOptions(options): { rules+: { 'prefer-conditional-expression'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-else-if"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'prefer-conditional-expression'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-conditional-expression'+: { severity: severity } } },
    },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    preferConst: {
      // An option value or an array of multiple option values.
      options: {
        // Allowed values: `"all"`, `"any"`
        withDestructuring(destructuring): { rules+: { 'prefer-const'+: { options+: { destructuring: destructuring } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'prefer-const'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'prefer-const'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-const'+: { severity: severity } } },
    },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    preferForOf: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-for-of'+: { severity: severity } } },
    },
    // Warns for class methods that do not use 'this'.
    preferFunctionOverMethod: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'prefer-function-over-method'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-public"`, `"allow-protected"`
      withOptions(options): { rules+: { 'prefer-function-over-method'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-public"`, `"allow-protected"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'prefer-function-over-method'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-function-over-method'+: { severity: severity } } },
    },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    preferMethodSignature: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-method-signature'+: { severity: severity } } },
    },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    preferObjectSpread: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-object-spread'+: { severity: severity } } },
    },
    // Requires that private variables are marked as `readonly` if they're never modified outside of the constructor.
    preferReadonly: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'prefer-readonly'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"only-inline-lambdas"`
      withOptions(options): { rules+: { 'prefer-readonly'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"only-inline-lambdas"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'prefer-readonly'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-readonly'+: { severity: severity } } },
    },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    preferSwitch: {
      // An option value or an array of multiple option values.
      options: {
        withMinCases(minCases): { rules+: { 'prefer-switch'+: { options+: { 'min-cases': minCases } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'prefer-switch'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'prefer-switch'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-switch'+: { severity: severity } } },
    },
    // Prefer a template expression over string literal concatenation.
    preferTemplate: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'prefer-template'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-single-concat"`
      withOptions(options): { rules+: { 'prefer-template'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-single-concat"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'prefer-template'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-template'+: { severity: severity } } },
    },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    preferWhile: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'prefer-while'+: { severity: severity } } },
    },
    // Requires any function or method that returns a promise to be marked async.
    promiseFunctionAsync: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'promise-function-async'+: { severity: severity } } },
    },
    // Requires single or double quotes for string literals.
    quotemark: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { quotemark+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"single"`, `"double"`, `"jsx-single"`, `"jsx-double"`, `"avoid-escape"`, `"avoid-template"`
      withOptions(options): { rules+: { quotemark+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"single"`, `"double"`, `"jsx-single"`, `"jsx-double"`, `"avoid-escape"`, `"avoid-template"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { quotemark+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { quotemark+: { severity: severity } } },
    },
    // Requires the radix parameter to be specified when calling `parseInt`.
    radix: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { radix+: { severity: severity } } },
    },
    // When adding two variables, operands must both be of type number or of type string.
    restrictPlusOperands: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'restrict-plus-operands'+: { severity: severity } } },
    },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    returnUndefined: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'return-undefined'+: { severity: severity } } },
    },
    // Enforces consistent semicolon usage at the end of every statement.
    semicolon: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { semicolon+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      withOptions(options): { rules+: { semicolon+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`, `"never"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { semicolon+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { semicolon+: { severity: severity } } },
    },
    // Require or disallow a space before function parenthesis
    spaceBeforeFunctionParen: {
      // An option value or an array of multiple option values.
      options: {
        // Allowed values: `"always"`, `"never"`
        withAnonymous(anonymous): { rules+: { 'space-before-function-paren'+: { options+: { anonymous: anonymous } } } },
        // Allowed values: `"always"`, `"never"`
        withAsyncArrow(asyncArrow): { rules+: { 'space-before-function-paren'+: { options+: { asyncArrow: asyncArrow } } } },
        // Allowed values: `"always"`, `"never"`
        withConstructor(constructor): { rules+: { 'space-before-function-paren'+: { options+: { constructor: constructor } } } },
        // Allowed values: `"always"`, `"never"`
        withMethod(method): { rules+: { 'space-before-function-paren'+: { options+: { method: method } } } },
        // Allowed values: `"always"`, `"never"`
        withNamed(named): { rules+: { 'space-before-function-paren'+: { options+: { named: named } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'space-before-function-paren'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'space-before-function-paren'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'space-before-function-paren'+: { severity: severity } } },
    },
    // Enforces spaces within parentheses or disallow them.
    spaceWithinParens: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'space-within-parens'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'space-within-parens'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'space-within-parens'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'space-within-parens'+: { severity: severity } } },
    },
    // Restricts the types allowed in boolean expressions. By default only booleans are allowed.
    //
    // The following nodes are checked:
    // * Arguments to the `!`, `&&`, and `||` operators
    // * The condition in a conditional expression (`cond ? x : y`)
    // * Conditions for `if`, `for`, `while`, and `do-while` statements.
    strictBooleanExpressions: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'strict-boolean-expressions'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-union"`, `"allow-undefined-union"`, `"allow-string"`, `"allow-enum"`, `"allow-number"`, `"allow-mix"`, `"allow-boolean-or-undefined"`, `"ignore-rhs"`
      withOptions(options): { rules+: { 'strict-boolean-expressions'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-union"`, `"allow-undefined-union"`, `"allow-string"`, `"allow-enum"`, `"allow-number"`, `"allow-mix"`, `"allow-boolean-or-undefined"`, `"ignore-rhs"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'strict-boolean-expressions'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'strict-boolean-expressions'+: { severity: severity } } },
    },
    // Warns for type predicates that are always true or always false.
    // Works for 'typeof' comparisons to constants (e.g. 'typeof foo === "string"'), and equality comparison to 'null'/'undefined'.
    // (TypeScript won't let you compare '1 === 2', but it has an exception for '1 === undefined'.)
    // Does not yet work for 'instanceof'.
    // Does *not* warn for 'if (x.y)' where 'x.y' is always truthy. For that, see strict-boolean-expressions.
    //
    // This rule requires `strictNullChecks` to work properly.
    strictTypePredicates: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'strict-type-predicates'+: { severity: severity } } },
    },
    // Require a `default` case in all `switch` statements.
    switchDefault: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'switch-default'+: { severity: severity } } },
    },
    // Checks whether the final clause of a switch statement ends in `break;`.
    switchFinalBreak: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'switch-final-break'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`
      withOptions(options): { rules+: { 'switch-final-break'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"always"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'switch-final-break'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'switch-final-break'+: { severity: severity } } },
    },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    trailingComma: {
      // An option value or an array of multiple option values.
      options: {
        multiline: {
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withArrays(arrays): { rules+: { 'trailing-comma'+: { options+: { multiline+: { arrays: arrays } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withExports(exports): { rules+: { 'trailing-comma'+: { options+: { multiline+: { exports: exports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withFunctions(functions): { rules+: { 'trailing-comma'+: { options+: { multiline+: { functions: functions } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withImports(imports): { rules+: { 'trailing-comma'+: { options+: { multiline+: { imports: imports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withObjects(objects): { rules+: { 'trailing-comma'+: { options+: { multiline+: { objects: objects } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withTypeLiterals(typeLiterals): { rules+: { 'trailing-comma'+: { options+: { multiline+: { typeLiterals: typeLiterals } } } } },
        },
        singleline: {
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withArrays(arrays): { rules+: { 'trailing-comma'+: { options+: { singleline+: { arrays: arrays } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withExports(exports): { rules+: { 'trailing-comma'+: { options+: { singleline+: { exports: exports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withFunctions(functions): { rules+: { 'trailing-comma'+: { options+: { singleline+: { functions: functions } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withImports(imports): { rules+: { 'trailing-comma'+: { options+: { singleline+: { imports: imports } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withObjects(objects): { rules+: { 'trailing-comma'+: { options+: { singleline+: { objects: objects } } } } },
          // Allowed values: `"always"`, `"never"`, `"ignore"`
          withTypeLiterals(typeLiterals): { rules+: { 'trailing-comma'+: { options+: { singleline+: { typeLiterals: typeLiterals } } } } },
        },
        // Option to forbid trailing comma after rest
        withEsSpecCompliant(esSpecCompliant): { rules+: { 'trailing-comma'+: { options+: { esSpecCompliant: esSpecCompliant } } } },
        // Allowed values: `"always"`, `"never"`
        withMultiline(multiline): { rules+: { 'trailing-comma'+: { options+: { multiline: multiline } } } },
        // Allowed values: `"always"`, `"never"`
        //
        // **Note:** This function merges passed data with existing values
        withMultilineMixin(multiline): { rules+: { 'trailing-comma'+: { options+: { multiline+: multiline } } } },
        // Allowed values: `"always"`, `"never"`
        withSingleline(singleline): { rules+: { 'trailing-comma'+: { options+: { singleline: singleline } } } },
        // Allowed values: `"always"`, `"never"`
        //
        // **Note:** This function merges passed data with existing values
        withSinglelineMixin(singleline): { rules+: { 'trailing-comma'+: { options+: { singleline+: singleline } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'trailing-comma'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'trailing-comma'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'trailing-comma'+: { severity: severity } } },
    },
    // Requires `===` and `!==` in place of `==` and `!=`.
    tripleEquals: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'triple-equals'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-check"`, `"allow-undefined-check"`
      withOptions(options): { rules+: { 'triple-equals'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"allow-null-check"`, `"allow-undefined-check"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'triple-equals'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'triple-equals'+: { severity: severity } } },
    },
    // Checks that type literal members are separated by semicolons.
    // Enforces a trailing semicolon for multiline type literals.
    typeLiteralDelimiter: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'type-literal-delimiter'+: { severity: severity } } },
    },
    // Requires type definitions to exist.
    typedef: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { typedef+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"call-signature"`, `"arrow-call-signature"`, `"parameter"`, `"arrow-parameter"`, `"property-declaration"`, `"variable-declaration"`, `"member-variable-declaration"`, `"object-destructuring"`, `"array-destructuring"`
      withOptions(options): { rules+: { typedef+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"call-signature"`, `"arrow-call-signature"`, `"parameter"`, `"arrow-parameter"`, `"property-declaration"`, `"variable-declaration"`, `"member-variable-declaration"`, `"object-destructuring"`, `"array-destructuring"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { typedef+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { typedef+: { severity: severity } } },
    },
    // Requires or disallows whitespace for type definitions.
    typedefWhitespace: {
      // An option value or an array of multiple option values.
      options: {
        // Allowed values: `"nospace"`, `"onespace"`, `"space"`
        withCallSignature(callSignature): { rules+: { 'typedef-whitespace'+: { options+: { 'call-signature': callSignature } } } },
        // Allowed values: `"nospace"`, `"onespace"`, `"space"`
        withIndexSignature(indexSignature): { rules+: { 'typedef-whitespace'+: { options+: { 'index-signature': indexSignature } } } },
        // Allowed values: `"nospace"`, `"onespace"`, `"space"`
        withParameter(parameter): { rules+: { 'typedef-whitespace'+: { options+: { parameter: parameter } } } },
        // Allowed values: `"nospace"`, `"onespace"`, `"space"`
        withPropertyDeclaration(propertyDeclaration): { rules+: { 'typedef-whitespace'+: { options+: { 'property-declaration': propertyDeclaration } } } },
        // Allowed values: `"nospace"`, `"onespace"`, `"space"`
        withVariableDeclaration(variableDeclaration): { rules+: { 'typedef-whitespace'+: { options+: { 'variable-declaration': variableDeclaration } } } },
      },
      // An option value or an array of multiple option values.
      withOptions(options): { rules+: { 'typedef-whitespace'+: { options: options } } },
      // An option value or an array of multiple option values.
      //
      // **Note:** This function merges passed data with existing values
      withOptionsMixin(options): { rules+: { 'typedef-whitespace'+: { options+: options } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'typedef-whitespace'+: { severity: severity } } },
    },
    // Makes sure result of `typeof` is compared to correct string values
    typeofCompare: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'typeof-compare'+: { severity: severity } } },
    },
    // Warns for any two overloads that could be unified into one by using a union or an optional/rest parameter.
    unifiedSignatures: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'unified-signatures'+: { severity: severity } } },
    },
    // Warns if an explicitly specified type argument is the default for that type parameter.
    useDefaultTypeParameter: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'use-default-type-parameter'+: { severity: severity } } },
    },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    useIsnan: {
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'use-isnan'+: { severity: severity } } },
    },
    // Checks variable names for various errors.
    variableName: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { 'variable-name'+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-format"`, `"require-const-for-all-caps"`, `"allow-leading-underscore"`, `"allow-trailing-underscore"`, `"allow-pascal-case"`, `"allow-snake-case"`, `"ban-keywords"`
      withOptions(options): { rules+: { 'variable-name'+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-format"`, `"require-const-for-all-caps"`, `"allow-leading-underscore"`, `"allow-trailing-underscore"`, `"allow-pascal-case"`, `"allow-snake-case"`, `"ban-keywords"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { 'variable-name'+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { 'variable-name'+: { severity: severity } } },
    },
    // Enforces whitespace style conventions.
    whitespace: {
      // Transforms each element using the function f.
      mapOptions(f): { rules+: { whitespace+: { options: std.map(f, super.options) } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-branch"`, `"check-decl"`, `"check-operator"`, `"check-module"`, `"check-separator"`, `"check-rest-spread"`, `"check-type"`, `"check-typecast"`, `"check-type-operator"`, `"check-preblock"`, `"check-postbrace"`
      withOptions(options): { rules+: { whitespace+: { options: if std.isArray(v=options) then options else [options] } } },
      // An option value or an array of multiple option values.
      //
      // Allowed values: `"check-branch"`, `"check-decl"`, `"check-operator"`, `"check-module"`, `"check-separator"`, `"check-rest-spread"`, `"check-type"`, `"check-typecast"`, `"check-type-operator"`, `"check-preblock"`, `"check-postbrace"`
      //
      // **Note:** This function appends passed data to existing values
      withOptionsMixin(options): { rules+: { whitespace+: { options+: if std.isArray(v=options) then options else [options] } } },
      // Severity level. Level "error" will cause exit code 2.
      //
      // Allowed values: `"default"`, `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
      //
      // Default: `"default"`
      withSeverity(severity): { rules+: { whitespace+: { severity: severity } } },
    },
    // Enforces function overloads to be consecutive.
    withAdjacentOverloadSignatures(adjacentOverloadSignatures): { rules+: { 'adjacent-overload-signatures': adjacentOverloadSignatures } },
    // Enforces function overloads to be consecutive.
    //
    // **Note:** This function merges passed data with existing values
    withAdjacentOverloadSignaturesMixin(adjacentOverloadSignatures): { rules+: { 'adjacent-overload-signatures'+: adjacentOverloadSignatures } },
    // Enforces vertical alignment.
    withAlign(align): { rules+: { align: align } },
    // Enforces vertical alignment.
    //
    // **Note:** This function merges passed data with existing values
    withAlignMixin(align): { rules+: { align+: align } },
    // Requires using either 'T[]' or 'Array<T>' for arrays.
    withArrayType(arrayType): { rules+: { 'array-type': arrayType } },
    // Requires using either 'T[]' or 'Array<T>' for arrays.
    //
    // **Note:** This function merges passed data with existing values
    withArrayTypeMixin(arrayType): { rules+: { 'array-type'+: arrayType } },
    // Requires parentheses around the parameters of arrow function definitions.
    withArrowParens(arrowParens): { rules+: { 'arrow-parens': arrowParens } },
    // Requires parentheses around the parameters of arrow function definitions.
    //
    // **Note:** This function merges passed data with existing values
    withArrowParensMixin(arrowParens): { rules+: { 'arrow-parens'+: arrowParens } },
    // Suggests to convert `() => { return x; }` to `() => x`.
    withArrowReturnShorthand(arrowReturnShorthand): { rules+: { 'arrow-return-shorthand': arrowReturnShorthand } },
    // Suggests to convert `() => { return x; }` to `() => x`.
    //
    // **Note:** This function merges passed data with existing values
    withArrowReturnShorthandMixin(arrowReturnShorthand): { rules+: { 'arrow-return-shorthand'+: arrowReturnShorthand } },
    // Warns for an awaited value that is not a Promise.
    withAwaitPromise(awaitPromise): { rules+: { 'await-promise': awaitPromise } },
    // Warns for an awaited value that is not a Promise.
    //
    // **Note:** This function merges passed data with existing values
    withAwaitPromiseMixin(awaitPromise): { rules+: { 'await-promise'+: awaitPromise } },
    // Bans the use of specific functions or global methods.
    withBan(ban): { rules+: { ban: ban } },
    // Bans the comma operator.
    withBanCommaOperator(banCommaOperator): { rules+: { 'ban-comma-operator': banCommaOperator } },
    // Bans the comma operator.
    //
    // **Note:** This function merges passed data with existing values
    withBanCommaOperatorMixin(banCommaOperator): { rules+: { 'ban-comma-operator'+: banCommaOperator } },
    // Bans the use of specific functions or global methods.
    //
    // **Note:** This function merges passed data with existing values
    withBanMixin(ban): { rules+: { ban+: ban } },
    // Bans "// @ts-ignore" comments from being used.
    withBanTsIgnore(banTsIgnore): { rules+: { 'ban-ts-ignore': banTsIgnore } },
    // Bans "// @ts-ignore" comments from being used.
    //
    // **Note:** This function merges passed data with existing values
    withBanTsIgnoreMixin(banTsIgnore): { rules+: { 'ban-ts-ignore'+: banTsIgnore } },
    // Bans specific types from being used. Does not ban the corresponding runtime objects from being used.
    withBanTypes(banTypes): { rules+: { 'ban-types': banTypes } },
    // Bans specific types from being used. Does not ban the corresponding runtime objects from being used.
    //
    // **Note:** This function merges passed data with existing values
    withBanTypesMixin(banTypes): { rules+: { 'ban-types'+: banTypes } },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    withBinaryExpressionOperandOrder(binaryExpressionOperandOrder): { rules+: { 'binary-expression-operand-order': binaryExpressionOperandOrder } },
    // In a binary expression, a literal should always be on the right-hand side if possible.
    // For example, prefer 'x + 1' over '1 + x'.
    //
    // **Note:** This function merges passed data with existing values
    withBinaryExpressionOperandOrderMixin(binaryExpressionOperandOrder): { rules+: { 'binary-expression-operand-order'+: binaryExpressionOperandOrder } },
    // An interface or literal type with just a call signature can be written as a function type.
    withCallableTypes(callableTypes): { rules+: { 'callable-types': callableTypes } },
    // An interface or literal type with just a call signature can be written as a function type.
    //
    // **Note:** This function merges passed data with existing values
    withCallableTypesMixin(callableTypes): { rules+: { 'callable-types'+: callableTypes } },
    // Enforces PascalCased class and interface names.
    withClassName(className): { rules+: { 'class-name': className } },
    // Enforces PascalCased class and interface names.
    //
    // **Note:** This function merges passed data with existing values
    withClassNameMixin(className): { rules+: { 'class-name'+: className } },
    // Enforces formatting rules for single-line comments.
    withCommentFormat(commentFormat): { rules+: { 'comment-format': commentFormat } },
    // Enforces formatting rules for single-line comments.
    //
    // **Note:** This function merges passed data with existing values
    withCommentFormatMixin(commentFormat): { rules+: { 'comment-format'+: commentFormat } },
    // Enforces documentation for important items be filled out.
    withCompletedDocs(completedDocs): { rules+: { 'completed-docs': completedDocs } },
    // Enforces documentation for important items be filled out.
    //
    // **Note:** This function merges passed data with existing values
    withCompletedDocsMixin(completedDocs): { rules+: { 'completed-docs'+: completedDocs } },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    withCurly(curly): { rules+: { curly: curly } },
    // Enforces braces for `if`/`for`/`do`/`while` statements.
    //
    // **Note:** This function merges passed data with existing values
    withCurlyMixin(curly): { rules+: { curly+: curly } },
    // Enforces a threshold of cyclomatic complexity.
    withCyclomaticComplexity(cyclomaticComplexity): { rules+: { 'cyclomatic-complexity': cyclomaticComplexity } },
    // Enforces a threshold of cyclomatic complexity.
    //
    // **Note:** This function merges passed data with existing values
    withCyclomaticComplexityMixin(cyclomaticComplexity): { rules+: { 'cyclomatic-complexity'+: cyclomaticComplexity } },
    // Warns when deprecated APIs are used.
    withDeprecation(deprecation): { rules+: { deprecation: deprecation } },
    // Warns when deprecated APIs are used.
    //
    // **Note:** This function merges passed data with existing values
    withDeprecationMixin(deprecation): { rules+: { deprecation+: deprecation } },
    // Enforces UTF-8 file encoding.
    withEncoding(encoding): { rules+: { encoding: encoding } },
    // Enforces UTF-8 file encoding.
    //
    // **Note:** This function merges passed data with existing values
    withEncodingMixin(encoding): { rules+: { encoding+: encoding } },
    // Ensures the file ends with a newline.
    withEofline(eofline): { rules+: { eofline: eofline } },
    // Ensures the file ends with a newline.
    //
    // **Note:** This function merges passed data with existing values
    withEoflineMixin(eofline): { rules+: { eofline+: eofline } },
    // Enforces a certain header comment for all files, matched by a regular expression.
    withFileHeader(fileHeader): { rules+: { 'file-header': fileHeader } },
    // Enforces a certain header comment for all files, matched by a regular expression.
    //
    // **Note:** This function merges passed data with existing values
    withFileHeaderMixin(fileHeader): { rules+: { 'file-header'+: fileHeader } },
    // Enforces a consistent file naming convention.
    withFileNameCasing(fileNameCasing): { rules+: { 'file-name-casing': if std.isArray(v=fileNameCasing) then fileNameCasing else [fileNameCasing] } },
    // Enforces a consistent file naming convention.
    //
    // **Note:** This function appends passed data to existing values
    withFileNameCasingMixin(fileNameCasing): { rules+: { 'file-name-casing'+: if std.isArray(v=fileNameCasing) then fileNameCasing else [fileNameCasing] } },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    withForin(forin): { rules+: { forin: forin } },
    // Requires a `for ... in` statement to be filtered with an `if` statement.
    //
    // **Note:** This function merges passed data with existing values
    withForinMixin(forin): { rules+: { forin+: forin } },
    // Prevents using the built-in Function constructor.
    withFunctionConstructor(functionConstructor): { rules+: { 'function-constructor': functionConstructor } },
    // Prevents using the built-in Function constructor.
    //
    // **Note:** This function merges passed data with existing values
    withFunctionConstructorMixin(functionConstructor): { rules+: { 'function-constructor'+: functionConstructor } },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    withImportBlacklist(importBlacklist): { rules+: { 'import-blacklist': importBlacklist } },
    // Disallows importing the specified modules directly via `import` and `require`.
    // Instead only sub modules may be imported from that module.
    //
    // **Note:** This function merges passed data with existing values
    withImportBlacklistMixin(importBlacklist): { rules+: { 'import-blacklist'+: importBlacklist } },
    // Ensures proper spacing between import statement keywords
    withImportSpacing(importSpacing): { rules+: { 'import-spacing': importSpacing } },
    // Ensures proper spacing between import statement keywords
    //
    // **Note:** This function merges passed data with existing values
    withImportSpacingMixin(importSpacing): { rules+: { 'import-spacing'+: importSpacing } },
    // Enforces indentation with tabs or spaces.
    withIndent(indent): { rules+: { indent: indent } },
    // Enforces indentation with tabs or spaces.
    //
    // **Note:** This function merges passed data with existing values
    withIndentMixin(indent): { rules+: { indent+: indent } },
    // Requires interface names to begin with a capital 'I'
    withInterfaceName(interfaceName): { rules+: { 'interface-name': interfaceName } },
    // Requires interface names to begin with a capital 'I'
    //
    // **Note:** This function merges passed data with existing values
    withInterfaceNameMixin(interfaceName): { rules+: { 'interface-name'+: interfaceName } },
    // Prefer an interface declaration over a type literal (`type T = { ... }`)
    withInterfaceOverTypeLiteral(interfaceOverTypeLiteral): { rules+: { 'interface-over-type-literal': interfaceOverTypeLiteral } },
    // Prefer an interface declaration over a type literal (`type T = { ... }`)
    //
    // **Note:** This function merges passed data with existing values
    withInterfaceOverTypeLiteralMixin(interfaceOverTypeLiteral): { rules+: { 'interface-over-type-literal'+: interfaceOverTypeLiteral } },
    // Enforces basic format rules for JSDoc comments.
    withJsdocFormat(jsdocFormat): { rules+: { 'jsdoc-format': jsdocFormat } },
    // Enforces basic format rules for JSDoc comments.
    //
    // **Note:** This function merges passed data with existing values
    withJsdocFormatMixin(jsdocFormat): { rules+: { 'jsdoc-format'+: jsdocFormat } },
    // Only allows labels in sensible locations.
    withLabelPosition(labelPosition): { rules+: { 'label-position': labelPosition } },
    // Only allows labels in sensible locations.
    //
    // **Note:** This function merges passed data with existing values
    withLabelPositionMixin(labelPosition): { rules+: { 'label-position'+: labelPosition } },
    // Enforces a consistent linebreak style.
    withLinebreakStyle(linebreakStyle): { rules+: { 'linebreak-style': linebreakStyle } },
    // Enforces a consistent linebreak style.
    //
    // **Note:** This function merges passed data with existing values
    withLinebreakStyleMixin(linebreakStyle): { rules+: { 'linebreak-style'+: linebreakStyle } },
    // Requires that a default import have the same name as the declaration it imports.
    // Does nothing for anonymous default exports.
    withMatchDefaultExportName(matchDefaultExportName): { rules+: { 'match-default-export-name': matchDefaultExportName } },
    // Requires that a default import have the same name as the declaration it imports.
    // Does nothing for anonymous default exports.
    //
    // **Note:** This function merges passed data with existing values
    withMatchDefaultExportNameMixin(matchDefaultExportName): { rules+: { 'match-default-export-name'+: matchDefaultExportName } },
    // A file may not contain more than the specified number of classes
    withMaxClassesPerFile(maxClassesPerFile): { rules+: { 'max-classes-per-file': maxClassesPerFile } },
    // A file may not contain more than the specified number of classes
    //
    // **Note:** This function merges passed data with existing values
    withMaxClassesPerFileMixin(maxClassesPerFile): { rules+: { 'max-classes-per-file'+: maxClassesPerFile } },
    // Requires files to remain under a certain number of lines
    withMaxFileLineCount(maxFileLineCount): { rules+: { 'max-file-line-count': maxFileLineCount } },
    // Requires files to remain under a certain number of lines
    //
    // **Note:** This function merges passed data with existing values
    withMaxFileLineCountMixin(maxFileLineCount): { rules+: { 'max-file-line-count'+: maxFileLineCount } },
    // Requires lines to be under a certain max length.
    withMaxLineLength(maxLineLength): { rules+: { 'max-line-length': maxLineLength } },
    // Requires lines to be under a certain max length.
    //
    // **Note:** This function merges passed data with existing values
    withMaxLineLengthMixin(maxLineLength): { rules+: { 'max-line-length'+: maxLineLength } },
    // Requires explicit visibility declarations for class members.
    withMemberAccess(memberAccess): { rules+: { 'member-access': memberAccess } },
    // Requires explicit visibility declarations for class members.
    //
    // **Note:** This function merges passed data with existing values
    withMemberAccessMixin(memberAccess): { rules+: { 'member-access'+: memberAccess } },
    // Enforces member ordering.
    withMemberOrdering(memberOrdering): { rules+: { 'member-ordering': memberOrdering } },
    // Enforces member ordering.
    //
    // **Note:** This function merges passed data with existing values
    withMemberOrderingMixin(memberOrdering): { rules+: { 'member-ordering'+: memberOrdering } },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    withNewParens(newParens): { rules+: { 'new-parens': newParens } },
    // Requires parentheses when invoking a constructor via the `new` keyword.
    //
    // **Note:** This function merges passed data with existing values
    withNewParensMixin(newParens): { rules+: { 'new-parens'+: newParens } },
    // Enforces blank line before return when not the only line in the block.
    withNewlineBeforeReturn(newlineBeforeReturn): { rules+: { 'newline-before-return': newlineBeforeReturn } },
    // Enforces blank line before return when not the only line in the block.
    //
    // **Note:** This function merges passed data with existing values
    withNewlineBeforeReturnMixin(newlineBeforeReturn): { rules+: { 'newline-before-return'+: newlineBeforeReturn } },
    // Requires that chained method calls be broken apart onto separate lines.
    withNewlinePerChainedCall(newlinePerChainedCall): { rules+: { 'newline-per-chained-call': newlinePerChainedCall } },
    // Requires that chained method calls be broken apart onto separate lines.
    //
    // **Note:** This function merges passed data with existing values
    withNewlinePerChainedCallMixin(newlinePerChainedCall): { rules+: { 'newline-per-chained-call'+: newlinePerChainedCall } },
    // Requires the use of `as Type` for type assertions instead of `<Type>`.
    withNoAngleBracketTypeAssertion(noAngleBracketTypeAssertion): { rules+: { 'no-angle-bracket-type-assertion': noAngleBracketTypeAssertion } },
    // Requires the use of `as Type` for type assertions instead of `<Type>`.
    //
    // **Note:** This function merges passed data with existing values
    withNoAngleBracketTypeAssertionMixin(noAngleBracketTypeAssertion): { rules+: { 'no-angle-bracket-type-assertion'+: noAngleBracketTypeAssertion } },
    // Disallows usages of `any` as a type declaration.
    withNoAny(noAny): { rules+: { 'no-any': noAny } },
    // Disallows usages of `any` as a type declaration.
    //
    // **Note:** This function merges passed data with existing values
    withNoAnyMixin(noAny): { rules+: { 'no-any'+: noAny } },
    // Disallows use of `arguments.callee`.
    withNoArg(noArg): { rules+: { 'no-arg': noArg } },
    // Disallows use of `arguments.callee`.
    //
    // **Note:** This function merges passed data with existing values
    withNoArgMixin(noArg): { rules+: { 'no-arg'+: noArg } },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    withNoAsyncWithoutAwait(noAsyncWithoutAwait): { rules+: { 'no-async-without-await': noAsyncWithoutAwait } },
    // Force functions marked async contain an await or return statement
    // https://palantir.github.io/tslint/rules/no-async-without-await/
    //
    // **Note:** This function merges passed data with existing values
    withNoAsyncWithoutAwaitMixin(noAsyncWithoutAwait): { rules+: { 'no-async-without-await'+: noAsyncWithoutAwait } },
    // Disallows bitwise operators.
    withNoBitwise(noBitwise): { rules+: { 'no-bitwise': noBitwise } },
    // Disallows bitwise operators.
    //
    // **Note:** This function merges passed data with existing values
    withNoBitwiseMixin(noBitwise): { rules+: { 'no-bitwise'+: noBitwise } },
    // Warns on comparison to a boolean literal, as in `x === true`.
    withNoBooleanLiteralCompare(noBooleanLiteralCompare): { rules+: { 'no-boolean-literal-compare': noBooleanLiteralCompare } },
    // Warns on comparison to a boolean literal, as in `x === true`.
    //
    // **Note:** This function merges passed data with existing values
    withNoBooleanLiteralCompareMixin(noBooleanLiteralCompare): { rules+: { 'no-boolean-literal-compare'+: noBooleanLiteralCompare } },
    // Disallows any type of assignment in conditionals.
    withNoConditionalAssignment(noConditionalAssignment): { rules+: { 'no-conditional-assignment': noConditionalAssignment } },
    // Disallows any type of assignment in conditionals.
    //
    // **Note:** This function merges passed data with existing values
    withNoConditionalAssignmentMixin(noConditionalAssignment): { rules+: { 'no-conditional-assignment'+: noConditionalAssignment } },
    // Disallows one or more blank lines in a row.
    withNoConsecutiveBlankLines(noConsecutiveBlankLines): { rules+: { 'no-consecutive-blank-lines': noConsecutiveBlankLines } },
    // Disallows one or more blank lines in a row.
    //
    // **Note:** This function merges passed data with existing values
    withNoConsecutiveBlankLinesMixin(noConsecutiveBlankLines): { rules+: { 'no-consecutive-blank-lines'+: noConsecutiveBlankLines } },
    // Bans the use of specified `console` methods.
    withNoConsole(noConsole): { rules+: { 'no-console': noConsole } },
    // Bans the use of specified `console` methods.
    //
    // **Note:** This function merges passed data with existing values
    withNoConsoleMixin(noConsole): { rules+: { 'no-console'+: noConsole } },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    withNoConstruct(noConstruct): { rules+: { 'no-construct': noConstruct } },
    // Disallows access to the constructors of `String`, `Number`, and `Boolean`.
    //
    // **Note:** This function merges passed data with existing values
    withNoConstructMixin(noConstruct): { rules+: { 'no-construct'+: noConstruct } },
    // Disallows `debugger` statements.
    withNoDebugger(noDebugger): { rules+: { 'no-debugger': noDebugger } },
    // Disallows `debugger` statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoDebuggerMixin(noDebugger): { rules+: { 'no-debugger'+: noDebugger } },
    // Disallows default exports in ES6-style modules.
    withNoDefaultExport(noDefaultExport): { rules+: { 'no-default-export': noDefaultExport } },
    // Disallows default exports in ES6-style modules.
    //
    // **Note:** This function merges passed data with existing values
    withNoDefaultExportMixin(noDefaultExport): { rules+: { 'no-default-export'+: noDefaultExport } },
    // Disallows multiple import statements from the same module.
    withNoDuplicateImports(noDuplicateImports): { rules+: { 'no-duplicate-imports': noDuplicateImports } },
    // Disallows multiple import statements from the same module.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateImportsMixin(noDuplicateImports): { rules+: { 'no-duplicate-imports'+: noDuplicateImports } },
    // Warns if 'super()' appears twice in a constructor.
    withNoDuplicateSuper(noDuplicateSuper): { rules+: { 'no-duplicate-super': noDuplicateSuper } },
    // Warns if 'super()' appears twice in a constructor.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateSuperMixin(noDuplicateSuper): { rules+: { 'no-duplicate-super'+: noDuplicateSuper } },
    // Prevents duplicate cases in switch statements.
    withNoDuplicateSwitchCase(noDuplicateSwitchCase): { rules+: { 'no-duplicate-switch-case': noDuplicateSwitchCase } },
    // Prevents duplicate cases in switch statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateSwitchCaseMixin(noDuplicateSwitchCase): { rules+: { 'no-duplicate-switch-case'+: noDuplicateSwitchCase } },
    // Disallows duplicate variable declarations in the same block scope.
    withNoDuplicateVariable(noDuplicateVariable): { rules+: { 'no-duplicate-variable': noDuplicateVariable } },
    // Disallows duplicate variable declarations in the same block scope.
    //
    // **Note:** This function merges passed data with existing values
    withNoDuplicateVariableMixin(noDuplicateVariable): { rules+: { 'no-duplicate-variable'+: noDuplicateVariable } },
    // Bans usage of the delete operator with computed key expressions.
    withNoDynamicDelete(noDynamicDelete): { rules+: { 'no-dynamic-delete': noDynamicDelete } },
    // Bans usage of the delete operator with computed key expressions.
    //
    // **Note:** This function merges passed data with existing values
    withNoDynamicDeleteMixin(noDynamicDelete): { rules+: { 'no-dynamic-delete'+: noDynamicDelete } },
    // Disallows empty blocks.
    withNoEmpty(noEmpty): { rules+: { 'no-empty': noEmpty } },
    // Forbids empty interfaces.
    withNoEmptyInterface(noEmptyInterface): { rules+: { 'no-empty-interface': noEmptyInterface } },
    // Forbids empty interfaces.
    //
    // **Note:** This function merges passed data with existing values
    withNoEmptyInterfaceMixin(noEmptyInterface): { rules+: { 'no-empty-interface'+: noEmptyInterface } },
    // Disallows empty blocks.
    //
    // **Note:** This function merges passed data with existing values
    withNoEmptyMixin(noEmpty): { rules+: { 'no-empty'+: noEmpty } },
    // Disallows `eval` function invocations.
    withNoEval(noEval): { rules+: { 'no-eval': noEval } },
    // Disallows `eval` function invocations.
    //
    // **Note:** This function merges passed data with existing values
    withNoEvalMixin(noEval): { rules+: { 'no-eval'+: noEval } },
    // Promises returned by functions must be handled appropriately.
    withNoFloatingPromises(noFloatingPromises): { rules+: { 'no-floating-promises': noFloatingPromises } },
    // Promises returned by functions must be handled appropriately.
    //
    // **Note:** This function merges passed data with existing values
    withNoFloatingPromisesMixin(noFloatingPromises): { rules+: { 'no-floating-promises'+: noFloatingPromises } },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    withNoForIn(noForIn): { rules+: { 'no-for-in': noForIn } },
    // Disallows iterating over an array with a for-in loop.
    withNoForInArray(noForInArray): { rules+: { 'no-for-in-array': noForInArray } },
    // Disallows iterating over an array with a for-in loop.
    //
    // **Note:** This function merges passed data with existing values
    withNoForInArrayMixin(noForInArray): { rules+: { 'no-for-in-array'+: noForInArray } },
    // Forbid for…in statements
    // https://palantir.github.io/tslint/rules/no-for-in/
    //
    // **Note:** This function merges passed data with existing values
    withNoForInMixin(noForIn): { rules+: { 'no-for-in'+: noForIn } },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    withNoImplicitDependencies(noImplicitDependencies): { rules+: { 'no-implicit-dependencies': noImplicitDependencies } },
    // Disallows importing modules that are not listed as dependency in the project's package.json.
    //
    // **Note:** This function merges passed data with existing values
    withNoImplicitDependenciesMixin(noImplicitDependencies): { rules+: { 'no-implicit-dependencies'+: noImplicitDependencies } },
    // Avoid import statements with side-effect.
    withNoImportSideEffect(noImportSideEffect): { rules+: { 'no-import-side-effect': noImportSideEffect } },
    // Avoid import statements with side-effect.
    //
    // **Note:** This function merges passed data with existing values
    withNoImportSideEffectMixin(noImportSideEffect): { rules+: { 'no-import-side-effect'+: noImportSideEffect } },
    // Disallows explicit type declarations for variables or parameters initialized to a number, string, or boolean.
    withNoInferrableTypes(noInferrableTypes): { rules+: { 'no-inferrable-types': noInferrableTypes } },
    // Disallows explicit type declarations for variables or parameters initialized to a number, string, or boolean.
    //
    // **Note:** This function merges passed data with existing values
    withNoInferrableTypesMixin(noInferrableTypes): { rules+: { 'no-inferrable-types'+: noInferrableTypes } },
    // Disallow type inference of {} (empty object type) at function and constructor call sites
    withNoInferredEmptyObjectType(noInferredEmptyObjectType): { rules+: { 'no-inferred-empty-object-type': noInferredEmptyObjectType } },
    // Disallow type inference of {} (empty object type) at function and constructor call sites
    //
    // **Note:** This function merges passed data with existing values
    withNoInferredEmptyObjectTypeMixin(noInferredEmptyObjectType): { rules+: { 'no-inferred-empty-object-type'+: noInferredEmptyObjectType } },
    // Disallows internal `module`
    withNoInternalModule(noInternalModule): { rules+: { 'no-internal-module': noInternalModule } },
    // Disallows internal `module`
    //
    // **Note:** This function merges passed data with existing values
    withNoInternalModuleMixin(noInternalModule): { rules+: { 'no-internal-module'+: noInternalModule } },
    // Warns on use of `${` in non-template strings.
    withNoInvalidTemplateStrings(noInvalidTemplateStrings): { rules+: { 'no-invalid-template-strings': noInvalidTemplateStrings } },
    // Warns on use of `${` in non-template strings.
    //
    // **Note:** This function merges passed data with existing values
    withNoInvalidTemplateStringsMixin(noInvalidTemplateStrings): { rules+: { 'no-invalid-template-strings'+: noInvalidTemplateStrings } },
    // Disallows using the `this` keyword outside of classes.
    withNoInvalidThis(noInvalidThis): { rules+: { 'no-invalid-this': noInvalidThis } },
    // Disallows using the `this` keyword outside of classes.
    //
    // **Note:** This function merges passed data with existing values
    withNoInvalidThisMixin(noInvalidThis): { rules+: { 'no-invalid-this'+: noInvalidThis } },
    // Disallow irregular whitespace outside of strings and comments
    withNoIrregularWhitespace(noIrregularWhitespace): { rules+: { 'no-irregular-whitespace': noIrregularWhitespace } },
    // Disallow irregular whitespace outside of strings and comments
    //
    // **Note:** This function merges passed data with existing values
    withNoIrregularWhitespaceMixin(noIrregularWhitespace): { rules+: { 'no-irregular-whitespace'+: noIrregularWhitespace } },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    withNoMagicNumbers(noMagicNumbers): { rules+: { 'no-magic-numbers': noMagicNumbers } },
    // Disallows the use constant number values outside of variable assignments.
    // When no list of allowed values is specified, -1, 0 and 1 are allowed by default.
    //
    // **Note:** This function merges passed data with existing values
    withNoMagicNumbersMixin(noMagicNumbers): { rules+: { 'no-magic-numbers'+: noMagicNumbers } },
    // Disallows mergeable namespaces in the same file.
    withNoMergeableNamespace(noMergeableNamespace): { rules+: { 'no-mergeable-namespace': noMergeableNamespace } },
    // Disallows mergeable namespaces in the same file.
    //
    // **Note:** This function merges passed data with existing values
    withNoMergeableNamespaceMixin(noMergeableNamespace): { rules+: { 'no-mergeable-namespace'+: noMergeableNamespace } },
    // Warns on apparent attempts to define constructors for interfaces or `new` for classes.
    withNoMisusedNew(noMisusedNew): { rules+: { 'no-misused-new': noMisusedNew } },
    // Warns on apparent attempts to define constructors for interfaces or `new` for classes.
    //
    // **Note:** This function merges passed data with existing values
    withNoMisusedNewMixin(noMisusedNew): { rules+: { 'no-misused-new'+: noMisusedNew } },
    // Disallows use of internal `module`s and `namespace`s.
    withNoNamespace(noNamespace): { rules+: { 'no-namespace': noNamespace } },
    // Disallows use of internal `module`s and `namespace`s.
    //
    // **Note:** This function merges passed data with existing values
    withNoNamespaceMixin(noNamespace): { rules+: { 'no-namespace'+: noNamespace } },
    // Disallows non-null assertions.
    withNoNonNullAssertion(noNonNullAssertion): { rules+: { 'no-non-null-assertion': noNonNullAssertion } },
    // Disallows non-null assertions.
    //
    // **Note:** This function merges passed data with existing values
    withNoNonNullAssertionMixin(noNonNullAssertion): { rules+: { 'no-non-null-assertion'+: noNonNullAssertion } },
    // Disallows use of the `null` keyword literal.
    withNoNullKeyword(noNullKeyword): { rules+: { 'no-null-keyword': noNullKeyword } },
    // Disallows use of the `null` keyword literal.
    //
    // **Note:** This function merges passed data with existing values
    withNoNullKeywordMixin(noNullKeyword): { rules+: { 'no-null-keyword'+: noNullKeyword } },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    withNoNullUndefinedUnion(noNullUndefinedUnion): { rules+: { 'no-null-undefined-union': noNullUndefinedUnion } },
    // Forbid explicitly declared or implicitly returned union types with both null and undefined as members
    // https://palantir.github.io/tslint/rules/no-null-undefined-union/
    //
    // **Note:** This function merges passed data with existing values
    withNoNullUndefinedUnionMixin(noNullUndefinedUnion): { rules+: { 'no-null-undefined-union'+: noNullUndefinedUnion } },
    // Forbids an object literal to appear in a type assertion expression.
    // Casting to `any` is still allowed.
    withNoObjectLiteralTypeAssertion(noObjectLiteralTypeAssertion): { rules+: { 'no-object-literal-type-assertion': noObjectLiteralTypeAssertion } },
    // Forbids an object literal to appear in a type assertion expression.
    // Casting to `any` is still allowed.
    //
    // **Note:** This function merges passed data with existing values
    withNoObjectLiteralTypeAssertionMixin(noObjectLiteralTypeAssertion): { rules+: { 'no-object-literal-type-assertion'+: noObjectLiteralTypeAssertion } },
    // Disallows parameter properties in class constructors.
    withNoParameterProperties(noParameterProperties): { rules+: { 'no-parameter-properties': noParameterProperties } },
    // Disallows parameter properties in class constructors.
    //
    // **Note:** This function merges passed data with existing values
    withNoParameterPropertiesMixin(noParameterProperties): { rules+: { 'no-parameter-properties'+: noParameterProperties } },
    // Disallows reassigning parameters.
    withNoParameterReassignment(noParameterReassignment): { rules+: { 'no-parameter-reassignment': noParameterReassignment } },
    // Disallows reassigning parameters.
    //
    // **Note:** This function merges passed data with existing values
    withNoParameterReassignmentMixin(noParameterReassignment): { rules+: { 'no-parameter-reassignment'+: noParameterReassignment } },
    // Forbids JSDoc which duplicates TypeScript functionality.
    withNoRedundantJsdoc(noRedundantJsdoc): { rules+: { 'no-redundant-jsdoc': noRedundantJsdoc } },
    // Forbids JSDoc which duplicates TypeScript functionality.
    //
    // **Note:** This function merges passed data with existing values
    withNoRedundantJsdocMixin(noRedundantJsdoc): { rules+: { 'no-redundant-jsdoc'+: noRedundantJsdoc } },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    withNoReference(noReference): { rules+: { 'no-reference': noReference } },
    // Don't `<reference types="foo" />` if you import `foo` anyway.
    withNoReferenceImport(noReferenceImport): { rules+: { 'no-reference-import': noReferenceImport } },
    // Don't `<reference types="foo" />` if you import `foo` anyway.
    //
    // **Note:** This function merges passed data with existing values
    withNoReferenceImportMixin(noReferenceImport): { rules+: { 'no-reference-import'+: noReferenceImport } },
    // Disallows `/// <reference path=>` imports (use ES6-style imports instead).
    //
    // **Note:** This function merges passed data with existing values
    withNoReferenceMixin(noReference): { rules+: { 'no-reference'+: noReference } },
    // Disallows invocation of `require()`.
    withNoRequireImports(noRequireImports): { rules+: { 'no-require-imports': noRequireImports } },
    // Disallows invocation of `require()`.
    //
    // **Note:** This function merges passed data with existing values
    withNoRequireImportsMixin(noRequireImports): { rules+: { 'no-require-imports'+: noRequireImports } },
    // Disallows unnecessary `return await`.
    withNoReturnAwait(noReturnAwait): { rules+: { 'no-return-await': noReturnAwait } },
    // Disallows unnecessary `return await`.
    //
    // **Note:** This function merges passed data with existing values
    withNoReturnAwaitMixin(noReturnAwait): { rules+: { 'no-return-await'+: noReturnAwait } },
    // Disallows shadowing variable declarations.
    withNoShadowedVariable(noShadowedVariable): { rules+: { 'no-shadowed-variable': noShadowedVariable } },
    // Disallows shadowing variable declarations.
    //
    // **Note:** This function merges passed data with existing values
    withNoShadowedVariableMixin(noShadowedVariable): { rules+: { 'no-shadowed-variable'+: noShadowedVariable } },
    // Forbids array literals to contain missing elements.
    withNoSparseArrays(noSparseArrays): { rules+: { 'no-sparse-arrays': noSparseArrays } },
    // Forbids array literals to contain missing elements.
    //
    // **Note:** This function merges passed data with existing values
    withNoSparseArraysMixin(noSparseArrays): { rules+: { 'no-sparse-arrays'+: noSparseArrays } },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    withNoStringLiteral(noStringLiteral): { rules+: { 'no-string-literal': noStringLiteral } },
    // Forbids unnecessary string literal property access.
    // Allows `obj["prop-erty"]` (can't be a regular property access).
    // Disallows `obj["property"]` (should be `obj.property`).
    //
    // **Note:** This function merges passed data with existing values
    withNoStringLiteralMixin(noStringLiteral): { rules+: { 'no-string-literal'+: noStringLiteral } },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    withNoStringThrow(noStringThrow): { rules+: { 'no-string-throw': noStringThrow } },
    // Flags throwing plain strings or concatenations of strings because only Errors produce proper stack traces.
    //
    // **Note:** This function merges passed data with existing values
    withNoStringThrowMixin(noStringThrow): { rules+: { 'no-string-throw'+: noStringThrow } },
    // Disallows importing any submodule.
    withNoSubmoduleImports(noSubmoduleImports): { rules+: { 'no-submodule-imports': noSubmoduleImports } },
    // Disallows importing any submodule.
    //
    // **Note:** This function merges passed data with existing values
    withNoSubmoduleImportsMixin(noSubmoduleImports): { rules+: { 'no-submodule-imports'+: noSubmoduleImports } },
    // Disallows falling through case statements.
    withNoSwitchCaseFallThrough(noSwitchCaseFallThrough): { rules+: { 'no-switch-case-fall-through': noSwitchCaseFallThrough } },
    // Disallows falling through case statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoSwitchCaseFallThroughMixin(noSwitchCaseFallThrough): { rules+: { 'no-switch-case-fall-through'+: noSwitchCaseFallThrough } },
    // Disallows unnecessary references to `this`.
    withNoThisAssignment(noThisAssignment): { rules+: { 'no-this-assignment': noThisAssignment } },
    // Disallows unnecessary references to `this`.
    //
    // **Note:** This function merges passed data with existing values
    withNoThisAssignmentMixin(noThisAssignment): { rules+: { 'no-this-assignment'+: noThisAssignment } },
    // Disallows trailing whitespace at the end of a line.
    withNoTrailingWhitespace(noTrailingWhitespace): { rules+: { 'no-trailing-whitespace': noTrailingWhitespace } },
    // Disallows trailing whitespace at the end of a line.
    //
    // **Note:** This function merges passed data with existing values
    withNoTrailingWhitespaceMixin(noTrailingWhitespace): { rules+: { 'no-trailing-whitespace'+: noTrailingWhitespace } },
    // Warns when a method is used as outside of a method call.
    withNoUnboundMethod(noUnboundMethod): { rules+: { 'no-unbound-method': noUnboundMethod } },
    // Warns when a method is used as outside of a method call.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnboundMethodMixin(noUnboundMethod): { rules+: { 'no-unbound-method'+: noUnboundMethod } },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    withNoUnnecessaryCallbackWrapper(noUnnecessaryCallbackWrapper): { rules+: { 'no-unnecessary-callback-wrapper': noUnnecessaryCallbackWrapper } },
    // Replaces `x => f(x)` with just `f`.
    // To catch more cases, enable `only-arrow-functions` and `arrow-return-shorthand` too.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryCallbackWrapperMixin(noUnnecessaryCallbackWrapper): { rules+: { 'no-unnecessary-callback-wrapper'+: noUnnecessaryCallbackWrapper } },
    // Disallows classes that are not strictly necessary.
    withNoUnnecessaryClass(noUnnecessaryClass): { rules+: { 'no-unnecessary-class': noUnnecessaryClass } },
    // Disallows classes that are not strictly necessary.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryClassMixin(noUnnecessaryClass): { rules+: { 'no-unnecessary-class'+: noUnnecessaryClass } },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    withNoUnnecessaryInitializer(noUnnecessaryInitializer): { rules+: { 'no-unnecessary-initializer': noUnnecessaryInitializer } },
    // Forbids a 'var'/'let' statement or destructuring initializer to be initialized to 'undefined'.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryInitializerMixin(noUnnecessaryInitializer): { rules+: { 'no-unnecessary-initializer'+: noUnnecessaryInitializer } },
    // Warns when a namespace qualifier (`A.x`) is unnecessary.
    withNoUnnecessaryQualifier(noUnnecessaryQualifier): { rules+: { 'no-unnecessary-qualifier': noUnnecessaryQualifier } },
    // Warns when a namespace qualifier (`A.x`) is unnecessary.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryQualifierMixin(noUnnecessaryQualifier): { rules+: { 'no-unnecessary-qualifier'+: noUnnecessaryQualifier } },
    // Warns if a type assertion does not change the type of an expression.
    withNoUnnecessaryTypeAssertion(noUnnecessaryTypeAssertion): { rules+: { 'no-unnecessary-type-assertion': noUnnecessaryTypeAssertion } },
    // Warns if a type assertion does not change the type of an expression.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnnecessaryTypeAssertionMixin(noUnnecessaryTypeAssertion): { rules+: { 'no-unnecessary-type-assertion'+: noUnnecessaryTypeAssertion } },
    // Warns when using an expression of type 'any' in a dynamic way.
    // Uses are only allowed if they would work for `{} | null | undefined`.
    // Type casts and tests are allowed.
    // Expressions that work on all values (such as `"" + x`) are allowed.
    withNoUnsafeAny(noUnsafeAny): { rules+: { 'no-unsafe-any': noUnsafeAny } },
    // Warns when using an expression of type 'any' in a dynamic way.
    // Uses are only allowed if they would work for `{} | null | undefined`.
    // Type casts and tests are allowed.
    // Expressions that work on all values (such as `"" + x`) are allowed.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnsafeAnyMixin(noUnsafeAny): { rules+: { 'no-unsafe-any'+: noUnsafeAny } },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    withNoUnsafeFinally(noUnsafeFinally): { rules+: { 'no-unsafe-finally': noUnsafeFinally } },
    // Disallows control flow statements, such as `return`, `continue` `break` and `throws` in finally blocks.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnsafeFinallyMixin(noUnsafeFinally): { rules+: { 'no-unsafe-finally'+: noUnsafeFinally } },
    // Disallows unused expression statements.
    withNoUnusedExpression(noUnusedExpression): { rules+: { 'no-unused-expression': noUnusedExpression } },
    // Disallows unused expression statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnusedExpressionMixin(noUnusedExpression): { rules+: { 'no-unused-expression'+: noUnusedExpression } },
    // Disallows unused imports, variables, functions and private class members. Similar to tsc's --noUnusedParameters and --noUnusedLocals options, but does not interrupt code compilation.
    withNoUnusedVariable(noUnusedVariable): { rules+: { 'no-unused-variable': noUnusedVariable } },
    // Disallows unused imports, variables, functions and private class members. Similar to tsc's --noUnusedParameters and --noUnusedLocals options, but does not interrupt code compilation.
    //
    // **Note:** This function merges passed data with existing values
    withNoUnusedVariableMixin(noUnusedVariable): { rules+: { 'no-unused-variable'+: noUnusedVariable } },
    // Disallows usage of variables before their declaration.
    withNoUseBeforeDeclare(noUseBeforeDeclare): { rules+: { 'no-use-before-declare': noUseBeforeDeclare } },
    // Disallows usage of variables before their declaration.
    //
    // **Note:** This function merges passed data with existing values
    withNoUseBeforeDeclareMixin(noUseBeforeDeclare): { rules+: { 'no-use-before-declare'+: noUseBeforeDeclare } },
    // Disallows usage of the `var` keyword.
    withNoVarKeyword(noVarKeyword): { rules+: { 'no-var-keyword': noVarKeyword } },
    // Disallows usage of the `var` keyword.
    //
    // **Note:** This function merges passed data with existing values
    withNoVarKeywordMixin(noVarKeyword): { rules+: { 'no-var-keyword'+: noVarKeyword } },
    // Disallows the use of require statements except in import statements.
    withNoVarRequires(noVarRequires): { rules+: { 'no-var-requires': noVarRequires } },
    // Disallows the use of require statements except in import statements.
    //
    // **Note:** This function merges passed data with existing values
    withNoVarRequiresMixin(noVarRequires): { rules+: { 'no-var-requires'+: noVarRequires } },
    // Requires expressions of type `void` to appear in statement position.
    withNoVoidExpression(noVoidExpression): { rules+: { 'no-void-expression': noVoidExpression } },
    // Requires expressions of type `void` to appear in statement position.
    //
    // **Note:** This function merges passed data with existing values
    withNoVoidExpressionMixin(noVoidExpression): { rules+: { 'no-void-expression'+: noVoidExpression } },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    withNumberLiteralFormat(numberLiteralFormat): { rules+: { 'number-literal-format': numberLiteralFormat } },
    // Checks that decimal literals should begin with '0.' instead of just '.', and should not end with a trailing '0'.
    //
    // **Note:** This function merges passed data with existing values
    withNumberLiteralFormatMixin(numberLiteralFormat): { rules+: { 'number-literal-format'+: numberLiteralFormat } },
    // Enforces consistent object literal property quote style.
    withObjectLiteralKeyQuotes(objectLiteralKeyQuotes): { rules+: { 'object-literal-key-quotes': objectLiteralKeyQuotes } },
    // Enforces consistent object literal property quote style.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralKeyQuotesMixin(objectLiteralKeyQuotes): { rules+: { 'object-literal-key-quotes'+: objectLiteralKeyQuotes } },
    // Enforces use of ES6 object literal shorthand when possible.
    withObjectLiteralShorthand(objectLiteralShorthand): { rules+: { 'object-literal-shorthand': objectLiteralShorthand } },
    // Enforces use of ES6 object literal shorthand when possible.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralShorthandMixin(objectLiteralShorthand): { rules+: { 'object-literal-shorthand'+: objectLiteralShorthand } },
    // Checks ordering of keys in object literals.
    withObjectLiteralSortKeys(objectLiteralSortKeys): { rules+: { 'object-literal-sort-keys': objectLiteralSortKeys } },
    // Checks ordering of keys in object literals.
    //
    // **Note:** This function merges passed data with existing values
    withObjectLiteralSortKeysMixin(objectLiteralSortKeys): { rules+: { 'object-literal-sort-keys'+: objectLiteralSortKeys } },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    withOneLine(oneLine): { rules+: { 'one-line': oneLine } },
    // Requires the specified tokens to be on the same line as the expression preceding them.
    //
    // **Note:** This function merges passed data with existing values
    withOneLineMixin(oneLine): { rules+: { 'one-line'+: oneLine } },
    // Disallows multiple variable definitions in the same declaration statement.
    withOneVariablePerDeclaration(oneVariablePerDeclaration): { rules+: { 'one-variable-per-declaration': oneVariablePerDeclaration } },
    // Disallows multiple variable definitions in the same declaration statement.
    //
    // **Note:** This function merges passed data with existing values
    withOneVariablePerDeclarationMixin(oneVariablePerDeclaration): { rules+: { 'one-variable-per-declaration'+: oneVariablePerDeclaration } },
    // Disallows traditional (non-arrow) function expressions.
    withOnlyArrowFunctions(onlyArrowFunctions): { rules+: { 'only-arrow-functions': onlyArrowFunctions } },
    // Disallows traditional (non-arrow) function expressions.
    //
    // **Note:** This function merges passed data with existing values
    withOnlyArrowFunctionsMixin(onlyArrowFunctions): { rules+: { 'only-arrow-functions'+: onlyArrowFunctions } },
    // Requires that import statements be alphabetized.
    withOrderedImports(orderedImports): { rules+: { 'ordered-imports': orderedImports } },
    // Requires that import statements be alphabetized.
    //
    // **Note:** This function merges passed data with existing values
    withOrderedImportsMixin(orderedImports): { rules+: { 'ordered-imports'+: orderedImports } },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    withPreferConditionalExpression(preferConditionalExpression): { rules+: { 'prefer-conditional-expression': preferConditionalExpression } },
    // Recommends to use a conditional expression instead of assigning to the same thing in each branch of an if statement.
    //
    // **Note:** This function merges passed data with existing values
    withPreferConditionalExpressionMixin(preferConditionalExpression): { rules+: { 'prefer-conditional-expression'+: preferConditionalExpression } },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    withPreferConst(preferConst): { rules+: { 'prefer-const': preferConst } },
    // Requires that variable declarations use `const` instead of `let` and `var` if possible.
    //
    // **Note:** This function merges passed data with existing values
    withPreferConstMixin(preferConst): { rules+: { 'prefer-const'+: preferConst } },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    withPreferForOf(preferForOf): { rules+: { 'prefer-for-of': preferForOf } },
    // Recommends a 'for-of' loop over a standard 'for' loop if the index is only used to access the array being iterated.
    //
    // **Note:** This function merges passed data with existing values
    withPreferForOfMixin(preferForOf): { rules+: { 'prefer-for-of'+: preferForOf } },
    // Warns for class methods that do not use 'this'.
    withPreferFunctionOverMethod(preferFunctionOverMethod): { rules+: { 'prefer-function-over-method': preferFunctionOverMethod } },
    // Warns for class methods that do not use 'this'.
    //
    // **Note:** This function merges passed data with existing values
    withPreferFunctionOverMethodMixin(preferFunctionOverMethod): { rules+: { 'prefer-function-over-method'+: preferFunctionOverMethod } },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    withPreferMethodSignature(preferMethodSignature): { rules+: { 'prefer-method-signature': preferMethodSignature } },
    // Prefer `foo(): void` over `foo: () => void` in interfaces and types.
    //
    // **Note:** This function merges passed data with existing values
    withPreferMethodSignatureMixin(preferMethodSignature): { rules+: { 'prefer-method-signature'+: preferMethodSignature } },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    withPreferObjectSpread(preferObjectSpread): { rules+: { 'prefer-object-spread': preferObjectSpread } },
    // Enforces the use of the ES2015 object spread operator over `Object.assign()` where appropriate.
    //
    // **Note:** This function merges passed data with existing values
    withPreferObjectSpreadMixin(preferObjectSpread): { rules+: { 'prefer-object-spread'+: preferObjectSpread } },
    // Requires that private variables are marked as `readonly` if they're never modified outside of the constructor.
    withPreferReadonly(preferReadonly): { rules+: { 'prefer-readonly': preferReadonly } },
    // Requires that private variables are marked as `readonly` if they're never modified outside of the constructor.
    //
    // **Note:** This function merges passed data with existing values
    withPreferReadonlyMixin(preferReadonly): { rules+: { 'prefer-readonly'+: preferReadonly } },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    withPreferSwitch(preferSwitch): { rules+: { 'prefer-switch': preferSwitch } },
    // Prefer a `switch` statement to an `if` statement with simple `===` comparisons.
    //
    // **Note:** This function merges passed data with existing values
    withPreferSwitchMixin(preferSwitch): { rules+: { 'prefer-switch'+: preferSwitch } },
    // Prefer a template expression over string literal concatenation.
    withPreferTemplate(preferTemplate): { rules+: { 'prefer-template': preferTemplate } },
    // Prefer a template expression over string literal concatenation.
    //
    // **Note:** This function merges passed data with existing values
    withPreferTemplateMixin(preferTemplate): { rules+: { 'prefer-template'+: preferTemplate } },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    withPreferWhile(preferWhile): { rules+: { 'prefer-while': preferWhile } },
    // Prefer while loops instead of for loops without an initializer and incrementor.
    //
    // **Note:** This function merges passed data with existing values
    withPreferWhileMixin(preferWhile): { rules+: { 'prefer-while'+: preferWhile } },
    // Requires any function or method that returns a promise to be marked async.
    withPromiseFunctionAsync(promiseFunctionAsync): { rules+: { 'promise-function-async': promiseFunctionAsync } },
    // Requires any function or method that returns a promise to be marked async.
    //
    // **Note:** This function merges passed data with existing values
    withPromiseFunctionAsyncMixin(promiseFunctionAsync): { rules+: { 'promise-function-async'+: promiseFunctionAsync } },
    // Requires single or double quotes for string literals.
    withQuotemark(quotemark): { rules+: { quotemark: quotemark } },
    // Requires single or double quotes for string literals.
    //
    // **Note:** This function merges passed data with existing values
    withQuotemarkMixin(quotemark): { rules+: { quotemark+: quotemark } },
    // Requires the radix parameter to be specified when calling `parseInt`.
    withRadix(radix): { rules+: { radix: radix } },
    // Requires the radix parameter to be specified when calling `parseInt`.
    //
    // **Note:** This function merges passed data with existing values
    withRadixMixin(radix): { rules+: { radix+: radix } },
    // When adding two variables, operands must both be of type number or of type string.
    withRestrictPlusOperands(restrictPlusOperands): { rules+: { 'restrict-plus-operands': restrictPlusOperands } },
    // When adding two variables, operands must both be of type number or of type string.
    //
    // **Note:** This function merges passed data with existing values
    withRestrictPlusOperandsMixin(restrictPlusOperands): { rules+: { 'restrict-plus-operands'+: restrictPlusOperands } },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    withReturnUndefined(returnUndefined): { rules+: { 'return-undefined': returnUndefined } },
    // Prefer `return;` in void functions and `return undefined;` in value-returning functions.
    //
    // **Note:** This function merges passed data with existing values
    withReturnUndefinedMixin(returnUndefined): { rules+: { 'return-undefined'+: returnUndefined } },
    // Enforces consistent semicolon usage at the end of every statement.
    withSemicolon(semicolon): { rules+: { semicolon: semicolon } },
    // Enforces consistent semicolon usage at the end of every statement.
    //
    // **Note:** This function merges passed data with existing values
    withSemicolonMixin(semicolon): { rules+: { semicolon+: semicolon } },
    // Require or disallow a space before function parenthesis
    withSpaceBeforeFunctionParen(spaceBeforeFunctionParen): { rules+: { 'space-before-function-paren': spaceBeforeFunctionParen } },
    // Require or disallow a space before function parenthesis
    //
    // **Note:** This function merges passed data with existing values
    withSpaceBeforeFunctionParenMixin(spaceBeforeFunctionParen): { rules+: { 'space-before-function-paren'+: spaceBeforeFunctionParen } },
    // Enforces spaces within parentheses or disallow them.
    withSpaceWithinParens(spaceWithinParens): { rules+: { 'space-within-parens': spaceWithinParens } },
    // Enforces spaces within parentheses or disallow them.
    //
    // **Note:** This function merges passed data with existing values
    withSpaceWithinParensMixin(spaceWithinParens): { rules+: { 'space-within-parens'+: spaceWithinParens } },
    // Restricts the types allowed in boolean expressions. By default only booleans are allowed.
    //
    // The following nodes are checked:
    // * Arguments to the `!`, `&&`, and `||` operators
    // * The condition in a conditional expression (`cond ? x : y`)
    // * Conditions for `if`, `for`, `while`, and `do-while` statements.
    withStrictBooleanExpressions(strictBooleanExpressions): { rules+: { 'strict-boolean-expressions': strictBooleanExpressions } },
    // Restricts the types allowed in boolean expressions. By default only booleans are allowed.
    //
    // The following nodes are checked:
    // * Arguments to the `!`, `&&`, and `||` operators
    // * The condition in a conditional expression (`cond ? x : y`)
    // * Conditions for `if`, `for`, `while`, and `do-while` statements.
    //
    // **Note:** This function merges passed data with existing values
    withStrictBooleanExpressionsMixin(strictBooleanExpressions): { rules+: { 'strict-boolean-expressions'+: strictBooleanExpressions } },
    // Warns for type predicates that are always true or always false.
    // Works for 'typeof' comparisons to constants (e.g. 'typeof foo === "string"'), and equality comparison to 'null'/'undefined'.
    // (TypeScript won't let you compare '1 === 2', but it has an exception for '1 === undefined'.)
    // Does not yet work for 'instanceof'.
    // Does *not* warn for 'if (x.y)' where 'x.y' is always truthy. For that, see strict-boolean-expressions.
    //
    // This rule requires `strictNullChecks` to work properly.
    withStrictTypePredicates(strictTypePredicates): { rules+: { 'strict-type-predicates': strictTypePredicates } },
    // Warns for type predicates that are always true or always false.
    // Works for 'typeof' comparisons to constants (e.g. 'typeof foo === "string"'), and equality comparison to 'null'/'undefined'.
    // (TypeScript won't let you compare '1 === 2', but it has an exception for '1 === undefined'.)
    // Does not yet work for 'instanceof'.
    // Does *not* warn for 'if (x.y)' where 'x.y' is always truthy. For that, see strict-boolean-expressions.
    //
    // This rule requires `strictNullChecks` to work properly.
    //
    // **Note:** This function merges passed data with existing values
    withStrictTypePredicatesMixin(strictTypePredicates): { rules+: { 'strict-type-predicates'+: strictTypePredicates } },
    // Require a `default` case in all `switch` statements.
    withSwitchDefault(switchDefault): { rules+: { 'switch-default': switchDefault } },
    // Require a `default` case in all `switch` statements.
    //
    // **Note:** This function merges passed data with existing values
    withSwitchDefaultMixin(switchDefault): { rules+: { 'switch-default'+: switchDefault } },
    // Checks whether the final clause of a switch statement ends in `break;`.
    withSwitchFinalBreak(switchFinalBreak): { rules+: { 'switch-final-break': switchFinalBreak } },
    // Checks whether the final clause of a switch statement ends in `break;`.
    //
    // **Note:** This function merges passed data with existing values
    withSwitchFinalBreakMixin(switchFinalBreak): { rules+: { 'switch-final-break'+: switchFinalBreak } },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    withTrailingComma(trailingComma): { rules+: { 'trailing-comma': trailingComma } },
    // Requires or disallows trailing commas in array and object literals, destructuring assignments, function typings, named imports and exports and function parameters.
    //
    // **Note:** This function merges passed data with existing values
    withTrailingCommaMixin(trailingComma): { rules+: { 'trailing-comma'+: trailingComma } },
    // Requires `===` and `!==` in place of `==` and `!=`.
    withTripleEquals(tripleEquals): { rules+: { 'triple-equals': tripleEquals } },
    // Requires `===` and `!==` in place of `==` and `!=`.
    //
    // **Note:** This function merges passed data with existing values
    withTripleEqualsMixin(tripleEquals): { rules+: { 'triple-equals'+: tripleEquals } },
    // Checks that type literal members are separated by semicolons.
    // Enforces a trailing semicolon for multiline type literals.
    withTypeLiteralDelimiter(typeLiteralDelimiter): { rules+: { 'type-literal-delimiter': typeLiteralDelimiter } },
    // Checks that type literal members are separated by semicolons.
    // Enforces a trailing semicolon for multiline type literals.
    //
    // **Note:** This function merges passed data with existing values
    withTypeLiteralDelimiterMixin(typeLiteralDelimiter): { rules+: { 'type-literal-delimiter'+: typeLiteralDelimiter } },
    // Requires type definitions to exist.
    withTypedef(typedef): { rules+: { typedef: typedef } },
    // Requires type definitions to exist.
    //
    // **Note:** This function merges passed data with existing values
    withTypedefMixin(typedef): { rules+: { typedef+: typedef } },
    // Requires or disallows whitespace for type definitions.
    withTypedefWhitespace(typedefWhitespace): { rules+: { 'typedef-whitespace': typedefWhitespace } },
    // Requires or disallows whitespace for type definitions.
    //
    // **Note:** This function merges passed data with existing values
    withTypedefWhitespaceMixin(typedefWhitespace): { rules+: { 'typedef-whitespace'+: typedefWhitespace } },
    // Makes sure result of `typeof` is compared to correct string values
    withTypeofCompare(typeofCompare): { rules+: { 'typeof-compare': typeofCompare } },
    // Makes sure result of `typeof` is compared to correct string values
    //
    // **Note:** This function merges passed data with existing values
    withTypeofCompareMixin(typeofCompare): { rules+: { 'typeof-compare'+: typeofCompare } },
    // Warns for any two overloads that could be unified into one by using a union or an optional/rest parameter.
    withUnifiedSignatures(unifiedSignatures): { rules+: { 'unified-signatures': unifiedSignatures } },
    // Warns for any two overloads that could be unified into one by using a union or an optional/rest parameter.
    //
    // **Note:** This function merges passed data with existing values
    withUnifiedSignaturesMixin(unifiedSignatures): { rules+: { 'unified-signatures'+: unifiedSignatures } },
    // Warns if an explicitly specified type argument is the default for that type parameter.
    withUseDefaultTypeParameter(useDefaultTypeParameter): { rules+: { 'use-default-type-parameter': useDefaultTypeParameter } },
    // Warns if an explicitly specified type argument is the default for that type parameter.
    //
    // **Note:** This function merges passed data with existing values
    withUseDefaultTypeParameterMixin(useDefaultTypeParameter): { rules+: { 'use-default-type-parameter'+: useDefaultTypeParameter } },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    withUseIsnan(useIsnan): { rules+: { 'use-isnan': useIsnan } },
    // Enforces use of the `isNaN()` function to check for NaN references instead of a comparison to the `NaN` constant.
    //
    // **Note:** This function merges passed data with existing values
    withUseIsnanMixin(useIsnan): { rules+: { 'use-isnan'+: useIsnan } },
    // Checks variable names for various errors.
    withVariableName(variableName): { rules+: { 'variable-name': variableName } },
    // Checks variable names for various errors.
    //
    // **Note:** This function merges passed data with existing values
    withVariableNameMixin(variableName): { rules+: { 'variable-name'+: variableName } },
    // Enforces whitespace style conventions.
    withWhitespace(whitespace): { rules+: { whitespace: whitespace } },
    // Enforces whitespace style conventions.
    //
    // **Note:** This function merges passed data with existing values
    withWhitespaceMixin(whitespace): { rules+: { whitespace+: whitespace } },
  },
  // The severity level used when a rule specifies "default" as its severity level. If undefined, "error" is used.
  //
  // Allowed values: `"error"`, `"warning"`, `"warn"`, `"off"`, `"none"`
  //
  // Default: `"error"`
  withDefaultSeverity(defaultSeverity): { defaultSeverity: defaultSeverity },
  // The name of a built-in configuration preset, or a path or array of paths to other configuration files which are extended by this configuration. These values are handled using node module resolution semantics.
  withExtends(extends): { extends: if std.isArray(v=extends) then extends else [extends] },
  // The name of a built-in configuration preset, or a path or array of paths to other configuration files which are extended by this configuration. These values are handled using node module resolution semantics.
  //
  // **Note:** This function appends passed data to existing values
  withExtendsMixin(extends): { extends+: if std.isArray(v=extends) then extends else [extends] },
  withJsRules(jsRules): { jsRules: jsRules },
  // **Note:** This function merges passed data with existing values
  withJsRulesMixin(jsRules): { jsRules+: jsRules },
  // Additional linter options.
  withLinterOptions(linterOptions): { linterOptions: linterOptions },
  // Additional linter options.
  //
  // **Note:** This function merges passed data with existing values
  withLinterOptionsMixin(linterOptions): { linterOptions+: linterOptions },
  // A map of rules that will be used to lint TypeScript files. These rules apply to `.ts` and `.tsx` files.
  withRules(rules): { rules: rules },
  // A path to a directory or an array of paths to directories of custom rules. These values are handled using node module resolution semantics, if an `index.js` is placed in your rules directory.
  withRulesDirectory(rulesDirectory): { rulesDirectory: if std.isArray(v=rulesDirectory) then rulesDirectory else [rulesDirectory] },
  // A path to a directory or an array of paths to directories of custom rules. These values are handled using node module resolution semantics, if an `index.js` is placed in your rules directory.
  //
  // **Note:** This function appends passed data to existing values
  withRulesDirectoryMixin(rulesDirectory): { rulesDirectory+: if std.isArray(v=rulesDirectory) then rulesDirectory else [rulesDirectory] },
  // A map of rules that will be used to lint TypeScript files. These rules apply to `.ts` and `.tsx` files.
  //
  // **Note:** This function merges passed data with existing values
  withRulesMixin(rules): { rules+: rules },
}
