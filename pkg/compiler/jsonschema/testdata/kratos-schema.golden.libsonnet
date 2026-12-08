{
  // Cipher Algorithm Configuration
  ciphers: {
    // ciphering algorithm: One of the values: noop, aes, xchacha20-poly1305
    //
    // Allowed values: `"noop"`, `"aes"`, `"xchacha20-poly1305"`
    //
    // Default: `"noop"`
    withAlgorithm(algorithm): { ciphers+: { algorithm: algorithm } },
  },
  // Global outgoing network settings: Configure how outgoing network calls behave.
  clients: {
    // Global HTTP client configuration: Configure how outgoing HTTP calls behave.
    http: {
      // Transforms each element using the function f.
      mapPrivateIpExceptionUrls(f): { clients+: { http+: { private_ip_exception_urls: std.map(f, super.private_ip_exception_urls) } } },
      // Disallow private IP ranges: Disallow all outgoing HTTP calls to private IP ranges. This feature can help protect against SSRF attacks.
      //
      // Default: `false`
      withDisallowPrivateIpRanges(disallowPrivateIpRanges): { clients+: { http+: { disallow_private_ip_ranges: disallowPrivateIpRanges } } },
      // Add exempt URLs to private IP ranges: Allows the given URLs to be called despite them being in the private IP range. URLs need to have an exact and case-sensitive match to be excempt.
      //
      // Default: `[]`
      withPrivateIpExceptionUrls(privateIpExceptionUrls): { clients+: { http+: { private_ip_exception_urls: if std.isArray(v=privateIpExceptionUrls) then privateIpExceptionUrls else [privateIpExceptionUrls] } } },
      // Add exempt URLs to private IP ranges: Allows the given URLs to be called despite them being in the private IP range. URLs need to have an exact and case-sensitive match to be excempt.
      //
      // Default: `[]`
      //
      // **Note:** This function appends passed data to existing values
      withPrivateIpExceptionUrlsMixin(privateIpExceptionUrls): { clients+: { http+: { private_ip_exception_urls+: if std.isArray(v=privateIpExceptionUrls) then privateIpExceptionUrls else [privateIpExceptionUrls] } } },
    },
    // Global web_hook HTTP client configuration: Configure the global HTTP client of the web_hook action.
    webHook: {
      // Transforms each element using the function f.
      mapHeaderAllowlist(f): { clients+: { web_hook+: { header_allowlist: std.map(f, super.header_allowlist) } } },
      // Allowed request headers: List of request headers that are forwarded to the web hook target in canonical form.
      //
      // Default: `["Accept","Accept-Encoding","Accept-Language","Content-Length","Content-Type","Origin","Priority","Referer","Sec-Ch-Ua",...`
      withHeaderAllowlist(headerAllowlist): { clients+: { web_hook+: { header_allowlist: if std.isArray(v=headerAllowlist) then headerAllowlist else [headerAllowlist] } } },
      // Allowed request headers: List of request headers that are forwarded to the web hook target in canonical form.
      //
      // Default: `["Accept","Accept-Encoding","Accept-Language","Content-Length","Content-Type","Origin","Priority","Referer","Sec-Ch-Ua",...`
      //
      // **Note:** This function appends passed data to existing values
      withHeaderAllowlistMixin(headerAllowlist): { clients+: { web_hook+: { header_allowlist+: if std.isArray(v=headerAllowlist) then headerAllowlist else [headerAllowlist] } } },
    },
    // Global HTTP client configuration: Configure how outgoing HTTP calls behave.
    withHttp(http): { clients+: { http: http } },
    // Global HTTP client configuration: Configure how outgoing HTTP calls behave.
    //
    // **Note:** This function merges passed data with existing values
    withHttpMixin(http): { clients+: { http+: http } },
    // Global web_hook HTTP client configuration: Configure the global HTTP client of the web_hook action.
    withWebHook(webHook): { clients+: { web_hook: webHook } },
    // Global web_hook HTTP client configuration: Configure the global HTTP client of the web_hook action.
    //
    // **Note:** This function merges passed data with existing values
    withWebHookMixin(webHook): { clients+: { web_hook+: webHook } },
  },
  // HTTP Cookie Configuration: Configure the HTTP Cookies. Applies to both CSRF and session cookies.
  cookies: {
    // HTTP Cookie Domain: Sets the cookie domain for session and CSRF cookies. Useful when dealing with subdomains. Use with care!
    withDomain(domain): { cookies+: { domain: domain } },
    // HTTP  Cookie Path: Sets the session and CSRF cookie path. Use with care!
    //
    // Default: `"/"`
    withPath(path): { cookies+: { path: path } },
    // HTTP Cookie Same Site Configuration: Sets the session and CSRF cookie SameSite.
    //
    // Allowed values: `"Strict"`, `"Lax"`, `"None"`
    //
    // Default: `"Lax"`
    withSameSite(sameSite): { cookies+: { same_site: sameSite } },
    // Session Cookie Secure Flag: Sets the session secure flag. If unset, defaults to !dev mode.
    withSecure(secure): { cookies+: { secure: secure } },
  },
  // Courier configuration: The courier is responsible for sending and delivering messages over email, sms, and other means.
  courier: {
    // Helpers to construct a single item of `channels`.
    channels: {
      requestConfig: {
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        auth: {
          config: {
            // How the api key should be transferred
            //
            // Allowed values: `"header"`, `"cookie"`
            withIn(in_): { request_config+: { auth+: { config+: { 'in': in_ } } } },
            // The name of the api key
            withName(name): { request_config+: { auth+: { config+: { name: name } } } },
            // The value of the api key
            withValue(value): { request_config+: { auth+: { config+: { value: value } } } },
          },
          withConfig(config): { request_config+: { auth+: { config: config } } },
          // **Note:** This function merges passed data with existing values
          withConfigMixin(config): { request_config+: { auth+: { config+: config } } },
          // Allowed values: `"api_key"`
          withType(type): { request_config+: { auth+: { type: type } } },
        },
        withAdditionalProperties(additionalProperties): { request_config+: { additionalProperties: additionalProperties } },
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        withAuth(auth): { request_config+: { auth: auth } },
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        //
        // **Note:** This function merges passed data with existing values
        withAuthMixin(auth): { request_config+: { auth+: auth } },
        // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods which support HTTP body payloads
        //
        // Default: `"base64://ZnVuY3Rpb24oY3R4KSB7CiAgcmVjaXBpZW50OiBjdHgucmVjaXBpZW50LAogIHRlbXBsYXRlX3R5cGU6IGN0eC50ZW1wbGF0ZV90eXBlLAogIH...`
        withBody(body): { request_config+: { body: body } },
        // The HTTP headers that must be applied to request
        withHeaders(headers): { request_config+: { headers: headers } },
        // The HTTP headers that must be applied to request
        //
        // **Note:** This function merges passed data with existing values
        withHeadersMixin(headers): { request_config+: { headers+: headers } },
        // The HTTP method to use (GET, POST, etc). Defaults to POST.
        //
        // Default: `"POST"`
        withMethod(method): { request_config+: { method: method } },
        // HTTP address of API endpoint: This URL will be used to send the emails to.
        withUrl(url): { request_config+: { url: url } },
      },
      // Channel id: The channel id. Corresponds to the .via property of the identity schema for recovery, verification, etc. Currently only sms is supported.
      //
      // Allowed values: `"sms"`
      withId(id): { id: id },
      withRequestConfig(requestConfig): { request_config: requestConfig },
      // **Note:** This function merges passed data with existing values
      withRequestConfigMixin(requestConfig): { request_config+: requestConfig },
      // Channel type: The channel type. Currently only http is supported.
      //
      // Allowed values: `"http"`
      withType(type): { type: type },
    },
    // HTTP Configuration: Configures outgoing emails using HTTP.
    http: {
      requestConfig: {
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        auth: {
          config: {
            // How the api key should be transferred
            //
            // Allowed values: `"header"`, `"cookie"`
            withIn(in_): { courier+: { http+: { request_config+: { auth+: { config+: { 'in': in_ } } } } } },
            // The name of the api key
            withName(name): { courier+: { http+: { request_config+: { auth+: { config+: { name: name } } } } } },
            // The value of the api key
            withValue(value): { courier+: { http+: { request_config+: { auth+: { config+: { value: value } } } } } },
          },
          withConfig(config): { courier+: { http+: { request_config+: { auth+: { config: config } } } } },
          // **Note:** This function merges passed data with existing values
          withConfigMixin(config): { courier+: { http+: { request_config+: { auth+: { config+: config } } } } },
          // Allowed values: `"api_key"`
          withType(type): { courier+: { http+: { request_config+: { auth+: { type: type } } } } },
        },
        withAdditionalProperties(additionalProperties): { courier+: { http+: { request_config+: { additionalProperties: additionalProperties } } } },
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        withAuth(auth): { courier+: { http+: { request_config+: { auth: auth } } } },
        // Auth mechanisms: Define which auth mechanism to use for auth with the HTTP email provider
        //
        // **Note:** This function merges passed data with existing values
        withAuthMixin(auth): { courier+: { http+: { request_config+: { auth+: auth } } } },
        // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods which support HTTP body payloads
        //
        // Default: `"base64://ZnVuY3Rpb24oY3R4KSB7CiAgcmVjaXBpZW50OiBjdHgucmVjaXBpZW50LAogIHRlbXBsYXRlX3R5cGU6IGN0eC50ZW1wbGF0ZV90eXBlLAogIH...`
        withBody(body): { courier+: { http+: { request_config+: { body: body } } } },
        // The HTTP headers that must be applied to request
        withHeaders(headers): { courier+: { http+: { request_config+: { headers: headers } } } },
        // The HTTP headers that must be applied to request
        //
        // **Note:** This function merges passed data with existing values
        withHeadersMixin(headers): { courier+: { http+: { request_config+: { headers+: headers } } } },
        // The HTTP method to use (GET, POST, etc). Defaults to POST.
        //
        // Default: `"POST"`
        withMethod(method): { courier+: { http+: { request_config+: { method: method } } } },
        // HTTP address of API endpoint: This URL will be used to send the emails to.
        withUrl(url): { courier+: { http+: { request_config+: { url: url } } } },
      },
      withRequestConfig(requestConfig): { courier+: { http+: { request_config: requestConfig } } },
      // **Note:** This function merges passed data with existing values
      withRequestConfigMixin(requestConfig): { courier+: { http+: { request_config+: requestConfig } } },
    },
    // Transforms each element using the function f.
    mapChannels(f): { courier+: { channels: std.map(f, super.channels) } },
    // SMTP Configuration: Configures outgoing emails using the SMTP protocol.
    smtp: {
      // SMTP Client certificate path: Path of the client X.509 certificate, in case of certificate based client authentication to the SMTP server.
      //
      // Default: `""`
      withClientCertPath(clientCertPath): { courier+: { smtp+: { client_cert_path: clientCertPath } } },
      // SMTP Client private key path: Path of the client certificate private key, in case of certificate based client authentication to the SMTP server
      //
      // Default: `""`
      withClientKeyPath(clientKeyPath): { courier+: { smtp+: { client_key_path: clientKeyPath } } },
      // SMTP connection string: This URI will be used to connect to the SMTP server. Use the scheme smtps for implicit TLS sessions or smtp for explicit StartTLS/cleartext sessions. Please note that TLS is always enforced with certificate trust verification by default for security reasons on both schemes. With the smtp scheme you can use the query parameter (`?disable_starttls=true`) to allow cleartext sessions or (`?disable_starttls=false`) to enforce StartTLS (default behaviour). Additionally, use the query parameter to allow (`?skip_ssl_verify=true`) or disallow (`?skip_ssl_verify=false`) self-signed TLS certificates (default behaviour) on both implicit and explicit TLS sessions.
      withConnectionUri(connectionUri): { courier+: { smtp+: { connection_uri: connectionUri } } },
      // SMTP Sender Address: The recipient of an email will see this as the sender address.
      //
      // Default: `"no-reply@ory.kratos.sh"`
      withFromAddress(fromAddress): { courier+: { smtp+: { from_address: fromAddress } } },
      // SMTP Sender Name: The recipient of an email will see this as the sender name.
      withFromName(fromName): { courier+: { smtp+: { from_name: fromName } } },
      // SMTP Headers: These headers will be passed in the SMTP conversation -- e.g. when using the AWS SES SMTP interface for cross-account sending.
      withHeaders(headers): { courier+: { smtp+: { headers: headers } } },
      // SMTP Headers: These headers will be passed in the SMTP conversation -- e.g. when using the AWS SES SMTP interface for cross-account sending.
      //
      // **Note:** This function merges passed data with existing values
      withHeadersMixin(headers): { courier+: { smtp+: { headers+: headers } } },
      // SMTP HELO/EHLO name: Identifier used in the SMTP HELO/EHLO command. Some SMTP relays require a unique identifier.
      //
      // Default: `"localhost"`
      withLocalName(localName): { courier+: { smtp+: { local_name: localName } } },
    },
    templates: {
      loginCode: {
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { login_code+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { login_code+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { login_code+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { login_code+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { login_code+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { login_code+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { login_code+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { login_code+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { login_code+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { login_code+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { login_code+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { login_code+: { valid+: { sms+: sms } } } } },
        },
        withValid(valid): { courier+: { templates+: { login_code+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { login_code+: { valid+: valid } } } },
      },
      recovery: {
        invalid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { recovery+: { invalid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { recovery+: { invalid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery+: { invalid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery+: { invalid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { recovery+: { invalid+: { email+: { subject: subject } } } } } },
          },
          withEmail(email): { courier+: { templates+: { recovery+: { invalid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { recovery+: { invalid+: { email+: email } } } } },
        },
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { recovery+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { recovery+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { recovery+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { recovery+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { recovery+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { recovery+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { recovery+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { recovery+: { valid+: { sms+: sms } } } } },
        },
        withInvalid(invalid): { courier+: { templates+: { recovery+: { invalid: invalid } } } },
        // **Note:** This function merges passed data with existing values
        withInvalidMixin(invalid): { courier+: { templates+: { recovery+: { invalid+: invalid } } } },
        withValid(valid): { courier+: { templates+: { recovery+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { recovery+: { valid+: valid } } } },
      },
      recoveryCode: {
        invalid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { recovery_code+: { invalid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { recovery_code+: { invalid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery_code+: { invalid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery_code+: { invalid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { recovery_code+: { invalid+: { email+: { subject: subject } } } } } },
          },
          withEmail(email): { courier+: { templates+: { recovery_code+: { invalid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { recovery_code+: { invalid+: { email+: email } } } } },
        },
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { recovery_code+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { recovery_code+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery_code+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery_code+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { recovery_code+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { recovery_code+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { recovery_code+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { recovery_code+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { recovery_code+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { recovery_code+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { recovery_code+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { recovery_code+: { valid+: { sms+: sms } } } } },
        },
        withInvalid(invalid): { courier+: { templates+: { recovery_code+: { invalid: invalid } } } },
        // **Note:** This function merges passed data with existing values
        withInvalidMixin(invalid): { courier+: { templates+: { recovery_code+: { invalid+: invalid } } } },
        withValid(valid): { courier+: { templates+: { recovery_code+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { recovery_code+: { valid+: valid } } } },
      },
      registrationCode: {
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { registration_code+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { registration_code+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { registration_code+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { registration_code+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { registration_code+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { registration_code+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { registration_code+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { registration_code+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { registration_code+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { registration_code+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { registration_code+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { registration_code+: { valid+: { sms+: sms } } } } },
        },
        withValid(valid): { courier+: { templates+: { registration_code+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { registration_code+: { valid+: valid } } } },
      },
      verification: {
        invalid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { verification+: { invalid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { verification+: { invalid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification+: { invalid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification+: { invalid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { verification+: { invalid+: { email+: { subject: subject } } } } } },
          },
          withEmail(email): { courier+: { templates+: { verification+: { invalid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { verification+: { invalid+: { email+: email } } } } },
        },
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { verification+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { verification+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { verification+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { verification+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { verification+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { verification+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { verification+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { verification+: { valid+: { sms+: sms } } } } },
        },
        withInvalid(invalid): { courier+: { templates+: { verification+: { invalid: invalid } } } },
        // **Note:** This function merges passed data with existing values
        withInvalidMixin(invalid): { courier+: { templates+: { verification+: { invalid+: invalid } } } },
        withValid(valid): { courier+: { templates+: { verification+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { verification+: { valid+: valid } } } },
      },
      verificationCode: {
        invalid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { verification_code+: { invalid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { verification_code+: { invalid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification_code+: { invalid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification_code+: { invalid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { verification_code+: { invalid+: { email+: { subject: subject } } } } } },
          },
          withEmail(email): { courier+: { templates+: { verification_code+: { invalid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { verification_code+: { invalid+: { email+: email } } } } },
        },
        valid: {
          email: {
            body: {
              // The default template used for sending out emails. The template can contain HTML
              withHtml(html): { courier+: { templates+: { verification_code+: { valid+: { email+: { body+: { html: html } } } } } } },
              // The fallback template for email clients that do not support html.
              withPlaintext(plaintext): { courier+: { templates+: { verification_code+: { valid+: { email+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification_code+: { valid+: { email+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification_code+: { valid+: { email+: { body+: body } } } } } },
            withSubject(subject): { courier+: { templates+: { verification_code+: { valid+: { email+: { subject: subject } } } } } },
          },
          sms: {
            body: {
              // A template send to the SMS provider.
              withPlaintext(plaintext): { courier+: { templates+: { verification_code+: { valid+: { sms+: { body+: { plaintext: plaintext } } } } } } },
            },
            withBody(body): { courier+: { templates+: { verification_code+: { valid+: { sms+: { body: body } } } } } },
            // **Note:** This function merges passed data with existing values
            withBodyMixin(body): { courier+: { templates+: { verification_code+: { valid+: { sms+: { body+: body } } } } } },
          },
          withEmail(email): { courier+: { templates+: { verification_code+: { valid+: { email: email } } } } },
          // **Note:** This function merges passed data with existing values
          withEmailMixin(email): { courier+: { templates+: { verification_code+: { valid+: { email+: email } } } } },
          withSms(sms): { courier+: { templates+: { verification_code+: { valid+: { sms: sms } } } } },
          // **Note:** This function merges passed data with existing values
          withSmsMixin(sms): { courier+: { templates+: { verification_code+: { valid+: { sms+: sms } } } } },
        },
        withInvalid(invalid): { courier+: { templates+: { verification_code+: { invalid: invalid } } } },
        // **Note:** This function merges passed data with existing values
        withInvalidMixin(invalid): { courier+: { templates+: { verification_code+: { invalid+: invalid } } } },
        withValid(valid): { courier+: { templates+: { verification_code+: { valid: valid } } } },
        // **Note:** This function merges passed data with existing values
        withValidMixin(valid): { courier+: { templates+: { verification_code+: { valid+: valid } } } },
      },
      withLoginCode(loginCode): { courier+: { templates+: { login_code: loginCode } } },
      // **Note:** This function merges passed data with existing values
      withLoginCodeMixin(loginCode): { courier+: { templates+: { login_code+: loginCode } } },
      withRecovery(recovery): { courier+: { templates+: { recovery: recovery } } },
      withRecoveryCode(recoveryCode): { courier+: { templates+: { recovery_code: recoveryCode } } },
      // **Note:** This function merges passed data with existing values
      withRecoveryCodeMixin(recoveryCode): { courier+: { templates+: { recovery_code+: recoveryCode } } },
      // **Note:** This function merges passed data with existing values
      withRecoveryMixin(recovery): { courier+: { templates+: { recovery+: recovery } } },
      withRegistrationCode(registrationCode): { courier+: { templates+: { registration_code: registrationCode } } },
      // **Note:** This function merges passed data with existing values
      withRegistrationCodeMixin(registrationCode): { courier+: { templates+: { registration_code+: registrationCode } } },
      withVerification(verification): { courier+: { templates+: { verification: verification } } },
      withVerificationCode(verificationCode): { courier+: { templates+: { verification_code: verificationCode } } },
      // **Note:** This function merges passed data with existing values
      withVerificationCodeMixin(verificationCode): { courier+: { templates+: { verification_code+: verificationCode } } },
      // **Note:** This function merges passed data with existing values
      withVerificationMixin(verification): { courier+: { templates+: { verification+: verification } } },
    },
    withChannels(channels): { courier+: { channels: if std.isArray(v=channels) then channels else [channels] } },
    // **Note:** This function appends passed data to existing values
    withChannelsMixin(channels): { courier+: { channels+: if std.isArray(v=channels) then channels else [channels] } },
    // Delivery Strategy: Defines how emails will be sent, either through SMTP (default) or HTTP.
    //
    // Allowed values: `"smtp"`, `"http"`
    //
    // Default: `"smtp"`
    withDeliveryStrategy(deliveryStrategy): { courier+: { delivery_strategy: deliveryStrategy } },
    // HTTP Configuration: Configures outgoing emails using HTTP.
    withHttp(http): { courier+: { http: http } },
    // HTTP Configuration: Configures outgoing emails using HTTP.
    //
    // **Note:** This function merges passed data with existing values
    withHttpMixin(http): { courier+: { http+: http } },
    // Defines the maximum number of times the sending of a message is retried after it failed before it is marked as abandoned
    //
    // Default: `5`
    withMessageRetries(messageRetries): { courier+: { message_retries: messageRetries } },
    // SMTP Configuration: Configures outgoing emails using the SMTP protocol.
    withSmtp(smtp): { courier+: { smtp: smtp } },
    // SMTP Configuration: Configures outgoing emails using the SMTP protocol.
    //
    // **Note:** This function merges passed data with existing values
    withSmtpMixin(smtp): { courier+: { smtp+: smtp } },
    // Override message templates: You can override certain or all message templates by pointing this key to the path where the templates are located.
    withTemplateOverridePath(templateOverridePath): { courier+: { template_override_path: templateOverridePath } },
    withTemplates(templates): { courier+: { templates: templates } },
    // **Note:** This function merges passed data with existing values
    withTemplatesMixin(templates): { courier+: { templates+: templates } },
    // Configures the dispatch worker.
    withWorker(worker): { courier+: { worker: worker } },
    // Configures the dispatch worker.
    //
    // **Note:** This function merges passed data with existing values
    withWorkerMixin(worker): { courier+: { worker+: worker } },
    // Configures the dispatch worker.
    worker: {
      // Defines how many messages are pulled from the queue at once.
      //
      // Default: `10`
      withPullCount(pullCount): { courier+: { worker+: { pull_count: pullCount } } },
      // Defines how long the worker waits before pulling messages from the queue again.
      //
      // Default: `"1s"`
      withPullWait(pullWait): { courier+: { worker+: { pull_wait: pullWait } } },
    },
  },
  // Database related configuration: Miscellaneous settings used in database related tasks (cleanup, etc.)
  database: {
    // Database cleanup settings: Settings that controls how the database cleanup process is configured (delays, batch size, etc.)
    cleanup: {
      // Delays between various database cleanup phases: Configures delays between each step of the cleanup process. It is useful to tune the process so it will be efficient and performant.
      sleep: {
        // Delay between each table cleanups: Controls the delay time between cleaning each table in one cleanup iteration
        //
        // Default: `"1m"`
        withTables(tables): { database+: { cleanup+: { sleep+: { tables: tables } } } },
      },
      // Number of records to clean in one iteration: Controls how many records should be purged from one table during database cleanup task
      //
      // Default: `100`
      withBatchSize(batchSize): { database+: { cleanup+: { batch_size: batchSize } } },
      // Remove records older than: Controls how old records do we want to leave
      //
      // Default: `"0s"`
      withOlderThan(olderThan): { database+: { cleanup+: { older_than: olderThan } } },
      // Delays between various database cleanup phases: Configures delays between each step of the cleanup process. It is useful to tune the process so it will be efficient and performant.
      withSleep(sleep): { database+: { cleanup+: { sleep: sleep } } },
      // Delays between various database cleanup phases: Configures delays between each step of the cleanup process. It is useful to tune the process so it will be efficient and performant.
      //
      // **Note:** This function merges passed data with existing values
      withSleepMixin(sleep): { database+: { cleanup+: { sleep+: sleep } } },
    },
    // Database cleanup settings: Settings that controls how the database cleanup process is configured (delays, batch size, etc.)
    withCleanup(cleanup): { database+: { cleanup: cleanup } },
    // Database cleanup settings: Settings that controls how the database cleanup process is configured (delays, batch size, etc.)
    //
    // **Note:** This function merges passed data with existing values
    withCleanupMixin(cleanup): { database+: { cleanup+: cleanup } },
  },
  // Enterprise features: Specifies enterprise features. Only effective in the Ory Network or with a valid license.
  enterprise: {
    // Fallback URL template for identity schemas: A fallback URL template used when looking up identity schemas.
    withIdentitySchemaFallbackUrlTemplate(identitySchemaFallbackUrlTemplate): { enterprise+: { identity_schema_fallback_url_template: identitySchemaFallbackUrlTemplate } },
  },
  // Feature flags
  featureFlags: {
    // Enable Ory Sessions caching: If enabled allows Ory Sessions to be cached. Only effective in the Ory Network.
    //
    // Default: `false`
    withCacheableSessions(cacheableSessions): { feature_flags+: { cacheable_sessions: cacheableSessions } },
    // Set Ory Session Edge Caching maximum age: Set how long Ory Sessions are cached on the edge. If unset, the session expiry will be used. Only effective in the Ory Network.
    withCacheableSessionsMaxAge(cacheableSessionsMaxAge): { feature_flags+: { cacheable_sessions_max_age: cacheableSessionsMaxAge } },
    // Enable new recovery screens to pick which address to send a recovery code/link to: If enabled, enable new recovery screens to pick which address to send a recovery code to, and can send a code via SMS. It is safe to toggle it back and forth, existing recovery flows will be handled with their respective logic. That is because it is decided at creation time whether a recovery flow is V1 or V2 and this cannot be changed afterwards. Thus, if a recovery flow is created with this flag enabled, it will be created as a recovery v2 flow. If this flag is disabled while this flow is still active, this flow will still be handled with the correct logic (v2).
    //
    // Default: `false`
    withChooseRecoveryAddress(chooseRecoveryAddress): { feature_flags+: { choose_recovery_address: chooseRecoveryAddress } },
    // Enable faster session extension: If enabled allows faster session extension by skipping the session lookup. Disabling this feature will be deprecated in the future.
    //
    // Default: `false`
    withFasterSessionExtend(fasterSessionExtend): { feature_flags+: { faster_session_extend: fasterSessionExtend } },
    // Always include show_verification_ui in continue_with: If true, restores the legacy behavior of always including `show_verification_ui` in the registration flow's `continue_with` when verification is enabled. If set to false, `show_verification_ui` is only set in `continue_with` if the `show_verification_ui` hook is used. This flag will be removed in the future.
    //
    // Default: `false`
    withLegacyContinueWithVerificationUi(legacyContinueWithVerificationUi): { feature_flags+: { legacy_continue_with_verification_ui: legacyContinueWithVerificationUi } },
    // Registration node group for OIDC: The node group to use for registration flows. Previously, the node group for the oidc method's profile fields was `oidc`. Going forward, it will be `default`. This switch can toggle between those two for backwards compatibility and will be removed in the future.
    //
    // Default: `false`
    withLegacyOidcRegistrationNodeGroup(legacyOidcRegistrationNodeGroup): { feature_flags+: { legacy_oidc_registration_node_group: legacyOidcRegistrationNodeGroup } },
    // Return a form error if the login identifier is not verified: If true, the login flow will return a form error if the login identifier is not verified, which restores legacy behavior. If this value is false, the `continue_with` array will contain a `show_verification_ui` hook instead.
    //
    // Default: `false`
    withLegacyRequireVerifiedLoginError(legacyRequireVerifiedLoginError): { feature_flags+: { legacy_require_verified_login_error: legacyRequireVerifiedLoginError } },
    // Registration node group: The node group to use for registration flows. Previously, the node group for the password method's profile fields was `password`. Going forward, it will be `default`. This switch can toggle between those two for backwards compatibility.
    //
    // Allowed values: `"password"`, `"default"`
    //
    // Default: `"default"`
    withPasswordProfileRegistrationNodeGroup(passwordProfileRegistrationNodeGroup): { feature_flags+: { password_profile_registration_node_group: passwordProfileRegistrationNodeGroup } },
    // Enable new flow transitions using `continue_with` items: If enabled allows new flow transitions using `continue_with` items.
    //
    // Default: `false`
    withUseContinueWithTransitions(useContinueWithTransitions): { feature_flags+: { use_continue_with_transitions: useContinueWithTransitions } },
  },
  // Hashing Algorithm Configuration
  hashers: {
    // Configuration for the Argon2id hasher.
    argon2: {
      // The memory dedicated for Kratos. As password hashing is very resource intense, Kratos will monitor the memory consumption and warn about high values.
      //
      // Default: `"1GB"`
      withDedicatedMemory(dedicatedMemory): { hashers+: { argon2+: { dedicated_memory: dedicatedMemory } } },
      // The standard deviation expected for hashing operations. If this value is exceeded you will be warned in the logs to adjust the parameters.
      //
      // Default: `"500ms"`
      withExpectedDeviation(expectedDeviation): { hashers+: { argon2+: { expected_deviation: expectedDeviation } } },
      // The time a hashing operation (~login latency) should take.
      //
      // Default: `"500ms"`
      withExpectedDuration(expectedDuration): { hashers+: { argon2+: { expected_duration: expectedDuration } } },
      // Default: `1`
      withIterations(iterations): { hashers+: { argon2+: { iterations: iterations } } },
      // Default: `32`
      withKeyLength(keyLength): { hashers+: { argon2+: { key_length: keyLength } } },
      // Default: `"128MB"`
      withMemory(memory): { hashers+: { argon2+: { memory: memory } } },
      // Number of parallel workers, defaults to 2*runtime.NumCPU().
      withParallelism(parallelism): { hashers+: { argon2+: { parallelism: parallelism } } },
      // Default: `16`
      withSaltLength(saltLength): { hashers+: { argon2+: { salt_length: saltLength } } },
    },
    // Configuration for the Bcrypt hasher. Minimum is 4 when --dev flag is used and 12 otherwise.
    bcrypt: {
      // Default: `12`
      withCost(cost): { hashers+: { bcrypt+: { cost: cost } } },
    },
    // Password hashing algorithm: One of the values: argon2, bcrypt.
    // Any other hashes will be migrated to the set algorithm once an identity authenticates using their password.
    //
    // Allowed values: `"argon2"`, `"bcrypt"`
    //
    // Default: `"bcrypt"`
    withAlgorithm(algorithm): { hashers+: { algorithm: algorithm } },
    // Configuration for the Argon2id hasher.
    withArgon2(argon2): { hashers+: { argon2: argon2 } },
    // Configuration for the Argon2id hasher.
    //
    // **Note:** This function merges passed data with existing values
    withArgon2Mixin(argon2): { hashers+: { argon2+: argon2 } },
    // Configuration for the Bcrypt hasher. Minimum is 4 when --dev flag is used and 12 otherwise.
    withBcrypt(bcrypt): { hashers+: { bcrypt: bcrypt } },
    // Configuration for the Bcrypt hasher. Minimum is 4 when --dev flag is used and 12 otherwise.
    //
    // **Note:** This function merges passed data with existing values
    withBcryptMixin(bcrypt): { hashers+: { bcrypt+: bcrypt } },
  },
  identity: {
    // Transforms each element using the function f.
    mapSchemas(f): { identity+: { schemas: std.map(f, super.schemas) } },
    // Helpers to construct a single item of `schemas`.
    //
    // All JSON Schemas for Identity Traits: Note that identities that used the "default_schema_url" field in older kratos versions will be corrupted unless you specify their schema url with the id "default" in this list.
    schemas: {
      // The schema's ID.
      withId(id): { id: id },
      // Is the schema enabled in self-service flows: If set to true, this schema can be used explicity in self-service flows by setting `identity_schema` query parameter to the schema's ID.
      //
      // Default: `false`
      withSelfserviceSelectable(selfserviceSelectable): { selfservice_selectable: selfserviceSelectable },
      // JSON Schema URL for identity traits schema: URL for JSON Schema which describes a identity's traits. Can be a file path, a https URL, or a base64 encoded string.
      withUrl(url): { url: url },
    },
    // The default Identity Schema: This Identity Schema will be used as the default for self-service flows. Its ID needs to exist in the "schemas" list.
    //
    // Default: `"default"`
    withDefaultSchemaId(defaultSchemaId): { identity+: { default_schema_id: defaultSchemaId } },
    // All JSON Schemas for Identity Traits: Note that identities that used the "default_schema_url" field in older kratos versions will be corrupted unless you specify their schema url with the id "default" in this list.
    withSchemas(schemas): { identity+: { schemas: if std.isArray(v=schemas) then schemas else [schemas] } },
    // All JSON Schemas for Identity Traits: Note that identities that used the "default_schema_url" field in older kratos versions will be corrupted unless you specify their schema url with the id "default" in this list.
    //
    // **Note:** This function appends passed data to existing values
    withSchemasMixin(schemas): { identity+: { schemas+: if std.isArray(v=schemas) then schemas else [schemas] } },
  },
  // Configure logging using the following options. Logging will always be sent to stdout and stderr.
  log: {
    // The log format can either be text or JSON.
    //
    // Allowed values: `"json"`, `"text"`
    withFormat(format): { log+: { format: format } },
    // Leak Sensitive Log Values: If set will leak sensitive values (e.g. emails) in the logs.
    withLeakSensitiveValues(leakSensitiveValues): { log+: { leak_sensitive_values: leakSensitiveValues } },
    // Debug enables stack traces on errors. Can also be set using environment variable LOG_LEVEL.
    //
    // Allowed values: `"trace"`, `"debug"`, `"info"`, `"warning"`, `"error"`, `"fatal"`, `"panic"`
    //
    // Default: `"info"`
    withLevel(level): { log+: { level: level } },
    // Sensitive log value redaction text: Text to use, when redacting sensitive log value.
    withRedactionText(redactionText): { log+: { redaction_text: redactionText } },
  },
  // Transforms each element using the function f.
  mapConfig(f): { config: std.map(f, super.config) },
  // Transforms each element using the function f.
  mapOrganizations(f): { organizations: std.map(f, super.organizations) },
  // OAuth2 Provider Configuration
  oauth2Provider: {
    // HTTP Request Headers: These headers will be passed in HTTP request to the OAuth2 Provider.
    withHeaders(headers): { oauth2_provider+: { headers: headers } },
    // HTTP Request Headers: These headers will be passed in HTTP request to the OAuth2 Provider.
    //
    // **Note:** This function merges passed data with existing values
    withHeadersMixin(headers): { oauth2_provider+: { headers+: headers } },
    // Persist OAuth2 request between flows: Override the return_to query parameter with the OAuth2 provider request URL when perfoming an OAuth2 login flow.
    //
    // Default: `false`
    withOverrideReturnTo(overrideReturnTo): { oauth2_provider+: { override_return_to: overrideReturnTo } },
    // OAuth 2.0 Provider URL.: If set, the login and registration flows will handle the Ory OAuth 2.0 & OpenID `login_challenge` query parameter to serve as an OpenID Connect Provider. This URL should point to Ory Hydra when you are not running on the Ory Network and be left untouched otherwise.
    withUrl(url): { oauth2_provider+: { url: url } },
  },
  // Configure Preview Features
  preview: {
    // Default Read Consistency Level: The default consistency level to use when reading from the database. Defaults to `strong` to not break existing API contracts. Only set this to `eventual` if you can accept that other read APIs will suddenly return eventually consistent results. It is only effective in Ory Network.
    //
    // Allowed values: `"strong"`, `"eventual"`
    //
    // Default: `"strong"`
    withDefaultReadConsistencyLevel(defaultReadConsistencyLevel): { preview+: { default_read_consistency_level: defaultReadConsistencyLevel } },
  },
  secrets: {
    // Transforms each element using the function f.
    mapCipher(f): { secrets+: { cipher: std.map(f, super.cipher) } },
    // Transforms each element using the function f.
    mapCookie(f): { secrets+: { cookie: std.map(f, super.cookie) } },
    // Transforms each element using the function f.
    mapDefault(f): { secrets+: { default: std.map(f, super.default) } },
    // Transforms each element using the function f.
    mapPagination(f): { secrets+: { pagination: std.map(f, super.pagination) } },
    // Secrets to use for encryption by cipher: The first secret in the array is used for encryption data while all other keys are used to decrypt older data that were signed with.
    withCipher(cipher): { secrets+: { cipher: if std.isArray(v=cipher) then cipher else [cipher] } },
    // Secrets to use for encryption by cipher: The first secret in the array is used for encryption data while all other keys are used to decrypt older data that were signed with.
    //
    // **Note:** This function appends passed data to existing values
    withCipherMixin(cipher): { secrets+: { cipher+: if std.isArray(v=cipher) then cipher else [cipher] } },
    // Signing Keys for Cookies: The first secret in the array is used for encrypting cookies while all other keys are used to decrypt older cookies that were signed with that old secret.
    withCookie(cookie): { secrets+: { cookie: if std.isArray(v=cookie) then cookie else [cookie] } },
    // Signing Keys for Cookies: The first secret in the array is used for encrypting cookies while all other keys are used to decrypt older cookies that were signed with that old secret.
    //
    // **Note:** This function appends passed data to existing values
    withCookieMixin(cookie): { secrets+: { cookie+: if std.isArray(v=cookie) then cookie else [cookie] } },
    // Default Encryption Signing Secrets: The first secret in the array is used for signing and encrypting things while all other keys are used to verify and decrypt older things that were signed with that old secret.
    withDefault(default): { secrets+: { default: if std.isArray(v=default) then default else [default] } },
    // Default Encryption Signing Secrets: The first secret in the array is used for signing and encrypting things while all other keys are used to verify and decrypt older things that were signed with that old secret.
    //
    // **Note:** This function appends passed data to existing values
    withDefaultMixin(default): { secrets+: { default+: if std.isArray(v=default) then default else [default] } },
    // Secrets to encrypt the pagination token: To avoid clients reverse-engineering and relying on the implementation details of the pagination token, it is encrypted with these keys
    withPagination(pagination): { secrets+: { pagination: if std.isArray(v=pagination) then pagination else [pagination] } },
    // Secrets to encrypt the pagination token: To avoid clients reverse-engineering and relying on the implementation details of the pagination token, it is encrypted with these keys
    //
    // **Note:** This function appends passed data to existing values
    withPaginationMixin(pagination): { secrets+: { pagination+: if std.isArray(v=pagination) then pagination else [pagination] } },
  },
  security: {
    accountEnumeration: {
      // Mitigate account enumeration by making it harder to figure out if an identifier (email, phone number) exists or not. Enabling this setting degrades user experience. This setting does not mitigate all possible attack vectors yet.
      //
      // Default: `false`
      withMitigate(mitigate): { security+: { account_enumeration+: { mitigate: mitigate } } },
    },
    withAccountEnumeration(accountEnumeration): { security+: { account_enumeration: accountEnumeration } },
    // **Note:** This function merges passed data with existing values
    withAccountEnumerationMixin(accountEnumeration): { security+: { account_enumeration+: accountEnumeration } },
  },
  selfservice: {
    flows: {
      error_: {
        // Ory Kratos Error UI URL: URL where the Ory Kratos Error UI is hosted. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/error"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { 'error'+: { ui_url: uiUrl } } } },
      },
      login: {
        after: {
          code: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { code+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { code+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { code+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { code+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"revoke_active_sessions"`
            withHook(hook): { hook: hook },
          },
          lookupSecret: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { lookup_secret+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { lookup_secret+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { lookup_secret+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { lookup_secret+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { login+: { after+: { hooks: std.map(f, super.hooks) } } } } },
          oidc: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { oidc+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { oidc+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { oidc+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { oidc+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          passkey: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { passkey+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { passkey+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { passkey+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { passkey+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          password: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { password+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { password+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { password+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { password+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          totp: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { totp+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { totp+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { totp+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { totp+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          webauthn: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"revoke_active_sessions"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { login+: { after+: { webauthn+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { webauthn+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { webauthn+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { webauthn+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          withCode(code): { selfservice+: { flows+: { login+: { after+: { code: code } } } } },
          // **Note:** This function merges passed data with existing values
          withCodeMixin(code): { selfservice+: { flows+: { login+: { after+: { code+: code } } } } },
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { login+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
          withHooks(hooks): { selfservice+: { flows+: { login+: { after+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { login+: { after+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          withLookupSecret(lookupSecret): { selfservice+: { flows+: { login+: { after+: { lookup_secret: lookupSecret } } } } },
          // **Note:** This function merges passed data with existing values
          withLookupSecretMixin(lookupSecret): { selfservice+: { flows+: { login+: { after+: { lookup_secret+: lookupSecret } } } } },
          withOidc(oidc): { selfservice+: { flows+: { login+: { after+: { oidc: oidc } } } } },
          // **Note:** This function merges passed data with existing values
          withOidcMixin(oidc): { selfservice+: { flows+: { login+: { after+: { oidc+: oidc } } } } },
          withPasskey(passkey): { selfservice+: { flows+: { login+: { after+: { passkey: passkey } } } } },
          // **Note:** This function merges passed data with existing values
          withPasskeyMixin(passkey): { selfservice+: { flows+: { login+: { after+: { passkey+: passkey } } } } },
          withPassword(password): { selfservice+: { flows+: { login+: { after+: { password: password } } } } },
          // **Note:** This function merges passed data with existing values
          withPasswordMixin(password): { selfservice+: { flows+: { login+: { after+: { password+: password } } } } },
          withTotp(totp): { selfservice+: { flows+: { login+: { after+: { totp: totp } } } } },
          // **Note:** This function merges passed data with existing values
          withTotpMixin(totp): { selfservice+: { flows+: { login+: { after+: { totp+: totp } } } } },
          withWebauthn(webauthn): { selfservice+: { flows+: { login+: { after+: { webauthn: webauthn } } } } },
          // **Note:** This function merges passed data with existing values
          withWebauthnMixin(webauthn): { selfservice+: { flows+: { login+: { after+: { webauthn+: webauthn } } } } },
        },
        before: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { login+: { before+: { hooks: std.map(f, super.hooks) } } } } },
          withHooks(hooks): { selfservice+: { flows+: { login+: { before+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { login+: { before+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { login+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { login+: { after+: after } } } },
        withBefore(before): { selfservice+: { flows+: { login+: { before: before } } } },
        // **Note:** This function merges passed data with existing values
        withBeforeMixin(before): { selfservice+: { flows+: { login+: { before+: before } } } },
        // Default: `"1h"`
        withLifespan(lifespan): { selfservice+: { flows+: { login+: { lifespan: lifespan } } } },
        // Login Flow Style: The style of the login flow. If set to `unified` the login flow will be a one-step process. If set to `identifier_first` (experimental!) the login flow will first ask for the identifier and then the credentials.
        //
        // Allowed values: `"unified"`, `"identifier_first"`
        //
        // Default: `"unified"`
        withStyle(style): { selfservice+: { flows+: { login+: { style: style } } } },
        // Login UI URL: URL where the Login UI is hosted. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/login"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { login+: { ui_url: uiUrl } } } },
      },
      logout: {
        after: {
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { logout+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { logout+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { logout+: { after+: after } } } },
      },
      // Account Recovery Configuration
      recovery: {
        after: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { recovery+: { after+: { hooks: std.map(f, super.hooks) } } } } },
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { recovery+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
          withHooks(hooks): { selfservice+: { flows+: { recovery+: { after+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { recovery+: { after+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        before: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { recovery+: { before+: { hooks: std.map(f, super.hooks) } } } } },
          withHooks(hooks): { selfservice+: { flows+: { recovery+: { before+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { recovery+: { before+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { recovery+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { recovery+: { after+: after } } } },
        withBefore(before): { selfservice+: { flows+: { recovery+: { before: before } } } },
        // **Note:** This function merges passed data with existing values
        withBeforeMixin(before): { selfservice+: { flows+: { recovery+: { before+: before } } } },
        // Enable Account Recovery: If set to true will enable [Account Recovery](https://www.ory.sh/kratos/docs/self-service/flows/password-reset-account-recovery/).
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { flows+: { recovery+: { enabled: enabled } } } },
        // Self-Service Recovery Request Lifespan: Sets how long the recovery request is valid. If expired, the user has to redo the flow.
        //
        // Default: `"1h"`
        withLifespan(lifespan): { selfservice+: { flows+: { recovery+: { lifespan: lifespan } } } },
        // Notify unknown recipients: Whether to notify recipients, if recovery was requested for their account.
        //
        // Default: `false`
        withNotifyUnknownRecipients(notifyUnknownRecipients): { selfservice+: { flows+: { recovery+: { notify_unknown_recipients: notifyUnknownRecipients } } } },
        // Recovery UI URL: URL where the Ory Recovery UI is hosted. This is the page where users request and complete account recovery. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/recovery"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { recovery+: { ui_url: uiUrl } } } },
        // Recovery Strategy: The strategy to use for recovery requests
        //
        // Allowed values: `"link"`, `"code"`
        //
        // Default: `"code"`
        withUse(use): { selfservice+: { flows+: { recovery+: { use: use } } } },
      },
      registration: {
        after: {
          code: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"session"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { code+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { code+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { code+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { code+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { hooks: std.map(f, super.hooks) } } } } },
          oidc: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"session"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { oidc+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { oidc+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { oidc+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { oidc+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          passkey: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"session"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { passkey+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { passkey+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { passkey+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { passkey+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          password: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"session"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { password+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { password+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { password+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { password+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          webauthn: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"session"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { registration+: { after+: { webauthn+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { webauthn+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { webauthn+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { webauthn+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          withCode(code): { selfservice+: { flows+: { registration+: { after+: { code: code } } } } },
          // **Note:** This function merges passed data with existing values
          withCodeMixin(code): { selfservice+: { flows+: { registration+: { after+: { code+: code } } } } },
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { registration+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
          withHooks(hooks): { selfservice+: { flows+: { registration+: { after+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { after+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          withOidc(oidc): { selfservice+: { flows+: { registration+: { after+: { oidc: oidc } } } } },
          // **Note:** This function merges passed data with existing values
          withOidcMixin(oidc): { selfservice+: { flows+: { registration+: { after+: { oidc+: oidc } } } } },
          withPasskey(passkey): { selfservice+: { flows+: { registration+: { after+: { passkey: passkey } } } } },
          // **Note:** This function merges passed data with existing values
          withPasskeyMixin(passkey): { selfservice+: { flows+: { registration+: { after+: { passkey+: passkey } } } } },
          withPassword(password): { selfservice+: { flows+: { registration+: { after+: { password: password } } } } },
          // **Note:** This function merges passed data with existing values
          withPasswordMixin(password): { selfservice+: { flows+: { registration+: { after+: { password+: password } } } } },
          withWebauthn(webauthn): { selfservice+: { flows+: { registration+: { after+: { webauthn: webauthn } } } } },
          // **Note:** This function merges passed data with existing values
          withWebauthnMixin(webauthn): { selfservice+: { flows+: { registration+: { after+: { webauthn+: webauthn } } } } },
        },
        before: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { registration+: { before+: { hooks: std.map(f, super.hooks) } } } } },
          withHooks(hooks): { selfservice+: { flows+: { registration+: { before+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { registration+: { before+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { registration+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { registration+: { after+: after } } } },
        withBefore(before): { selfservice+: { flows+: { registration+: { before: before } } } },
        // **Note:** This function merges passed data with existing values
        withBeforeMixin(before): { selfservice+: { flows+: { registration+: { before+: before } } } },
        // Disable two-step registration: Deprecated, please use `style` instead.
        //
        // Default: `false`
        withEnableLegacyOneStep(enableLegacyOneStep): { selfservice+: { flows+: { registration+: { enable_legacy_one_step: enableLegacyOneStep } } } },
        // Enable User Registration: If set to true will enable [User Registration](https://www.ory.sh/kratos/docs/self-service/flows/user-registration/).
        //
        // Default: `true`
        withEnabled(enabled): { selfservice+: { flows+: { registration+: { enabled: enabled } } } },
        // Default: `"1h"`
        withLifespan(lifespan): { selfservice+: { flows+: { registration+: { lifespan: lifespan } } } },
        // Provide Login Hints on Failed Registration: When registration fails because an account with the given credentials or addresses previously signed up, provide login hints about available methods to sign in to the user.
        //
        // Default: `false`
        withLoginHints(loginHints): { selfservice+: { flows+: { registration+: { login_hints: loginHints } } } },
        // Registration Flow Style: The style of the registration flow. If set to `unified` the login flow will be a one-step process. If set to `profile_first` the registration flow will first ask for the profile information first, and then the credentials.
        //
        // Allowed values: `"unified"`, `"profile_first"`
        //
        // Default: `"profile_first"`
        withStyle(style): { selfservice+: { flows+: { registration+: { style: style } } } },
        // Registration UI URL: URL where the Registration UI is hosted. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/registration"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { registration+: { ui_url: uiUrl } } } },
      },
      settings: {
        after: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          lookupSecret: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { lookup_secret+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { lookup_secret+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { lookup_secret+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { lookup_secret+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { hooks: std.map(f, super.hooks) } } } } },
          oidc: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { oidc+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { oidc+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { oidc+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { oidc+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          passkey: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { passkey+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { passkey+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { passkey+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { passkey+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          password: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { password+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { password+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { password+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { password+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          profile: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { profile+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { profile+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { profile+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { profile+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          totp: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { totp+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { totp+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { totp+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { totp+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          webauthn: {
            // Helpers to construct a single item of `hooks`.
            hooks: {
              // Web-Hook Configuration: Define what the hook should do
              config: {
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                auth: {
                  config: {
                    // How the api key should be transferred
                    //
                    // Allowed values: `"header"`, `"cookie"`
                    withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                    // The name of the api key
                    withName(name): { config+: { auth+: { config+: { name: name } } } },
                    // The value of the api key
                    withValue(value): { config+: { auth+: { config+: { value: value } } } },
                  },
                  withConfig(config): { config+: { auth+: { config: config } } },
                  // **Note:** This function merges passed data with existing values
                  withConfigMixin(config): { config+: { auth+: { config+: config } } },
                  // Allowed values: `"api_key"`
                  withType(type): { config+: { auth+: { type: type } } },
                },
                // Response Handling: How the web hook should handle the response
                response: {
                  // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                  //
                  // Default: `false`
                  withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                  // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                  //
                  // Default: `false`
                  withParse(parse): { config+: { response+: { parse: parse } } },
                },
                withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                withAuth(auth): { config+: { auth: auth } },
                // Auth mechanisms: Define which auth mechanism the Web-Hook should use
                //
                // **Note:** This function merges passed data with existing values
                withAuthMixin(auth): { config+: { auth+: auth } },
                // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
                withBody(body): { config+: { body: body } },
                // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
                //
                // Default: `false`
                withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
                // Emit tracing events for this webhook on delivery or error
                //
                // Default: `true`
                withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
                // The HTTP headers that must be applied to the Web-Hook
                withHeaders(headers): { config+: { headers: headers } },
                // The HTTP headers that must be applied to the Web-Hook
                //
                // **Note:** This function merges passed data with existing values
                withHeadersMixin(headers): { config+: { headers+: headers } },
                // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
                withId(id): { config+: { id: id } },
                // The HTTP method to use (GET, POST, etc).
                withMethod(method): { config+: { method: method } },
                // Response Handling: How the web hook should handle the response
                withResponse(response): { config+: { response: response } },
                // Response Handling: How the web hook should handle the response
                //
                // **Note:** This function merges passed data with existing values
                withResponseMixin(response): { config+: { response+: response } },
                // The URL the Web-Hook should call
                withUrl(url): { config+: { url: url } },
              },
              // Web-Hook Configuration: Define what the hook should do
              withConfig(config): { config: config },
              // Web-Hook Configuration: Define what the hook should do
              //
              // **Note:** This function merges passed data with existing values
              withConfigMixin(config): { config+: config },
              // Allowed values: `"web_hook"`
              withHook(hook): { hook: hook },
            },
            // Transforms each element using the function f.
            mapHooks(f): { selfservice+: { flows+: { settings+: { after+: { webauthn+: { hooks: std.map(f, super.hooks) } } } } } },
            // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
            withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { webauthn+: { default_browser_return_url: defaultBrowserReturnUrl } } } } } },
            withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { webauthn+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
            // **Note:** This function appends passed data to existing values
            withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { webauthn+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } } },
          },
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { settings+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
          withHooks(hooks): { selfservice+: { flows+: { settings+: { after+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { after+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          withLookupSecret(lookupSecret): { selfservice+: { flows+: { settings+: { after+: { lookup_secret: lookupSecret } } } } },
          // **Note:** This function merges passed data with existing values
          withLookupSecretMixin(lookupSecret): { selfservice+: { flows+: { settings+: { after+: { lookup_secret+: lookupSecret } } } } },
          withOidc(oidc): { selfservice+: { flows+: { settings+: { after+: { oidc: oidc } } } } },
          // **Note:** This function merges passed data with existing values
          withOidcMixin(oidc): { selfservice+: { flows+: { settings+: { after+: { oidc+: oidc } } } } },
          withPasskey(passkey): { selfservice+: { flows+: { settings+: { after+: { passkey: passkey } } } } },
          // **Note:** This function merges passed data with existing values
          withPasskeyMixin(passkey): { selfservice+: { flows+: { settings+: { after+: { passkey+: passkey } } } } },
          withPassword(password): { selfservice+: { flows+: { settings+: { after+: { password: password } } } } },
          // **Note:** This function merges passed data with existing values
          withPasswordMixin(password): { selfservice+: { flows+: { settings+: { after+: { password+: password } } } } },
          withProfile(profile): { selfservice+: { flows+: { settings+: { after+: { profile: profile } } } } },
          // **Note:** This function merges passed data with existing values
          withProfileMixin(profile): { selfservice+: { flows+: { settings+: { after+: { profile+: profile } } } } },
          withTotp(totp): { selfservice+: { flows+: { settings+: { after+: { totp: totp } } } } },
          // **Note:** This function merges passed data with existing values
          withTotpMixin(totp): { selfservice+: { flows+: { settings+: { after+: { totp+: totp } } } } },
          withWebauthn(webauthn): { selfservice+: { flows+: { settings+: { after+: { webauthn: webauthn } } } } },
          // **Note:** This function merges passed data with existing values
          withWebauthnMixin(webauthn): { selfservice+: { flows+: { settings+: { after+: { webauthn+: webauthn } } } } },
        },
        before: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { settings+: { before+: { hooks: std.map(f, super.hooks) } } } } },
          withHooks(hooks): { selfservice+: { flows+: { settings+: { before+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { settings+: { before+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { settings+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { settings+: { after+: after } } } },
        withBefore(before): { selfservice+: { flows+: { settings+: { before: before } } } },
        // **Note:** This function merges passed data with existing values
        withBeforeMixin(before): { selfservice+: { flows+: { settings+: { before+: before } } } },
        // Default: `"1h"`
        withLifespan(lifespan): { selfservice+: { flows+: { settings+: { lifespan: lifespan } } } },
        // Default: `"1h"`
        withPrivilegedSessionMaxAge(privilegedSessionMaxAge): { selfservice+: { flows+: { settings+: { privileged_session_max_age: privilegedSessionMaxAge } } } },
        // Required Authenticator Assurance Level: Sets what Authenticator Assurance Level (used for 2FA) is required to access this feature. If set to `highest_available` then this endpoint requires the highest AAL the identity has set up. If set to `aal1` then the identity can access this feature without 2FA.
        //
        // Allowed values: `"aal1"`, `"highest_available"`
        //
        // Default: `"highest_available"`
        withRequiredAal(requiredAal): { selfservice+: { flows+: { settings+: { required_aal: requiredAal } } } },
        // URL of the Settings page.: URL where the Settings UI is hosted. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/settings"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { settings+: { ui_url: uiUrl } } } },
      },
      // Email and Phone Verification and Account Activation Configuration
      verification: {
        after: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { verification+: { after+: { hooks: std.map(f, super.hooks) } } } } },
          // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
          withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { flows+: { verification+: { after+: { default_browser_return_url: defaultBrowserReturnUrl } } } } },
          withHooks(hooks): { selfservice+: { flows+: { verification+: { after+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { verification+: { after+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        before: {
          // Helpers to construct a single item of `hooks`.
          hooks: {
            // Web-Hook Configuration: Define what the hook should do
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { config+: { auth+: { config+: { 'in': in_ } } } },
                  // The name of the api key
                  withName(name): { config+: { auth+: { config+: { name: name } } } },
                  // The value of the api key
                  withValue(value): { config+: { auth+: { config+: { value: value } } } },
                },
                withConfig(config): { config+: { auth+: { config: config } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { config+: { auth+: { config+: config } } },
                // Allowed values: `"api_key"`
                withType(type): { config+: { auth+: { type: type } } },
              },
              // Response Handling: How the web hook should handle the response
              response: {
                // Ignore the response from the web hook. If enabled the request will be made asynchronously which can be useful if you only wish to notify another system but do not parse the response.
                //
                // Default: `false`
                withIgnore(ignore): { config+: { response+: { ignore: ignore } } },
                // If enabled parses the response before saving the flow result. Set this value to true if you would like to modify the identity, for example identity metadata, before saving it during registration. When enabled, you may also abort the registration, verification, login or settings flow due to, for example, a validation flow. Head over to the [web hook documentation](https://www.ory.sh/docs/kratos/hooks/configure-hooks) for more information.
                //
                // Default: `false`
                withParse(parse): { config+: { response+: { parse: parse } } },
              },
              withAdditionalProperties(additionalProperties): { config+: { additionalProperties: additionalProperties } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { config+: { auth: auth } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { config+: { auth+: auth } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { config+: { body: body } },
              // Deprecated, please use `response.parse` instead. If enabled allows the web hook to interrupt / abort the self-service flow. It only applies to certain flows (registration/verification/login/settings) and requires a valid response format.
              //
              // Default: `false`
              withCanInterrupt(canInterrupt): { config+: { can_interrupt: canInterrupt } },
              // Emit tracing events for this webhook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { config+: { emit_analytics_event: emitAnalyticsEvent } },
              // The HTTP headers that must be applied to the Web-Hook
              withHeaders(headers): { config+: { headers: headers } },
              // The HTTP headers that must be applied to the Web-Hook
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { config+: { headers+: headers } },
              // The ID of the hook. Used to identify the hook in logs and errors. For debugging purposes only.
              withId(id): { config+: { id: id } },
              // The HTTP method to use (GET, POST, etc).
              withMethod(method): { config+: { method: method } },
              // Response Handling: How the web hook should handle the response
              withResponse(response): { config+: { response: response } },
              // Response Handling: How the web hook should handle the response
              //
              // **Note:** This function merges passed data with existing values
              withResponseMixin(response): { config+: { response+: response } },
              // The URL the Web-Hook should call
              withUrl(url): { config+: { url: url } },
            },
            // Web-Hook Configuration: Define what the hook should do
            withConfig(config): { config: config },
            // Web-Hook Configuration: Define what the hook should do
            //
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { config+: config },
            // Allowed values: `"web_hook"`
            withHook(hook): { hook: hook },
          },
          // Transforms each element using the function f.
          mapHooks(f): { selfservice+: { flows+: { verification+: { before+: { hooks: std.map(f, super.hooks) } } } } },
          withHooks(hooks): { selfservice+: { flows+: { verification+: { before+: { hooks: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
          // **Note:** This function appends passed data to existing values
          withHooksMixin(hooks): { selfservice+: { flows+: { verification+: { before+: { hooks+: if std.isArray(v=hooks) then hooks else [hooks] } } } } },
        },
        withAfter(after): { selfservice+: { flows+: { verification+: { after: after } } } },
        // **Note:** This function merges passed data with existing values
        withAfterMixin(after): { selfservice+: { flows+: { verification+: { after+: after } } } },
        withBefore(before): { selfservice+: { flows+: { verification+: { before: before } } } },
        // **Note:** This function merges passed data with existing values
        withBeforeMixin(before): { selfservice+: { flows+: { verification+: { before+: before } } } },
        // Enable Email/Phone Verification: If set to true will enable [Email and Phone Verification and Account Activation](https://www.ory.sh/kratos/docs/self-service/flows/verify-email-account-activation/).
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { flows+: { verification+: { enabled: enabled } } } },
        // Self-Service Verification Request Lifespan: Sets how long the verification request (for the UI interaction) is valid.
        //
        // Default: `"1h"`
        withLifespan(lifespan): { selfservice+: { flows+: { verification+: { lifespan: lifespan } } } },
        // Notify unknown recipients: Whether to notify recipients, if verification was requested for their address.
        //
        // Default: `false`
        withNotifyUnknownRecipients(notifyUnknownRecipients): { selfservice+: { flows+: { verification+: { notify_unknown_recipients: notifyUnknownRecipients } } } },
        // Verify UI URL: URL where the Ory Verify UI is hosted. This is the page where users activate and / or verify their email or telephone number. Check the [reference implementation](https://github.com/ory/kratos-selfservice-ui-node).
        //
        // Default: `"https://www.ory.sh/kratos/docs/fallback/verification"`
        withUiUrl(uiUrl): { selfservice+: { flows+: { verification+: { ui_url: uiUrl } } } },
        // Verification Strategy: The strategy to use for verification requests
        //
        // Allowed values: `"link"`, `"code"`
        //
        // Default: `"code"`
        withUse(use): { selfservice+: { flows+: { verification+: { use: use } } } },
      },
      withError(error_): { selfservice+: { flows+: { 'error': error_ } } },
      // **Note:** This function merges passed data with existing values
      withErrorMixin(error_): { selfservice+: { flows+: { 'error'+: error_ } } },
      withLogin(login): { selfservice+: { flows+: { login: login } } },
      // **Note:** This function merges passed data with existing values
      withLoginMixin(login): { selfservice+: { flows+: { login+: login } } },
      withLogout(logout): { selfservice+: { flows+: { logout: logout } } },
      // **Note:** This function merges passed data with existing values
      withLogoutMixin(logout): { selfservice+: { flows+: { logout+: logout } } },
      // Account Recovery Configuration
      withRecovery(recovery): { selfservice+: { flows+: { recovery: recovery } } },
      // Account Recovery Configuration
      //
      // **Note:** This function merges passed data with existing values
      withRecoveryMixin(recovery): { selfservice+: { flows+: { recovery+: recovery } } },
      withRegistration(registration): { selfservice+: { flows+: { registration: registration } } },
      // **Note:** This function merges passed data with existing values
      withRegistrationMixin(registration): { selfservice+: { flows+: { registration+: registration } } },
      withSettings(settings): { selfservice+: { flows+: { settings: settings } } },
      // **Note:** This function merges passed data with existing values
      withSettingsMixin(settings): { selfservice+: { flows+: { settings+: settings } } },
      // Email and Phone Verification and Account Activation Configuration
      withVerification(verification): { selfservice+: { flows+: { verification: verification } } },
      // Email and Phone Verification and Account Activation Configuration
      //
      // **Note:** This function merges passed data with existing values
      withVerificationMixin(verification): { selfservice+: { flows+: { verification+: verification } } },
    },
    // Transforms each element using the function f.
    mapAllowedReturnUrls(f): { selfservice+: { allowed_return_urls: std.map(f, super.allowed_return_urls) } },
    methods: {
      // Single Sign-On for B2B allows your customers to bring their own (workforce) identity server (e.g. OneLogin). This feature is not available in the open source licensed code.
      b2b: {
        config: {
          // Transforms each element using the function f.
          mapOrganizations(f): { selfservice+: { methods+: { b2b+: { config+: { organizations: std.map(f, super.organizations) } } } } },
          // Helpers to construct a single item of `organizations`.
          organizations: {
            // Transforms each element using the function f.
            mapDomains(f): { domains: std.map(f, super.domains) },
            withDomains(domains): { domains: if std.isArray(v=domains) then domains else [domains] },
            // **Note:** This function appends passed data to existing values
            withDomainsMixin(domains): { domains+: if std.isArray(v=domains) then domains else [domains] },
            // The ID of the organization.
            withId(id): { id: id },
            // The label of the organization.
            withLabel(label): { label: label },
          },
          withOrganizations(organizations): { selfservice+: { methods+: { b2b+: { config+: { organizations: if std.isArray(v=organizations) then organizations else [organizations] } } } } },
          // **Note:** This function appends passed data to existing values
          withOrganizationsMixin(organizations): { selfservice+: { methods+: { b2b+: { config+: { organizations+: if std.isArray(v=organizations) then organizations else [organizations] } } } } },
        },
        withConfig(config): { selfservice+: { methods+: { b2b+: { config: config } } } },
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { b2b+: { config+: config } } } },
      },
      code: {
        // Code Configuration: Additional configuration for the code strategy.
        config: {
          // How long a code is valid for
          //
          // Default: `"1h"`
          withLifespan(lifespan): { selfservice+: { methods+: { code+: { config+: { lifespan: lifespan } } } } },
          // Maximum number of times the code can be submitted before a flow is invalidated
          //
          // Default: `5`
          withMaxSubmissions(maxSubmissions): { selfservice+: { methods+: { code+: { config+: { max_submissions: maxSubmissions } } } } },
          // Enable Code OTP as a Fallback: Enabling this allows users to sign in with the code method, even if their identity schema or their credentials are not set up to use the code method. If enabled, a verified address (such as an email) will be used to send the code to the user. Use with caution and only if actually needed.
          //
          // Default: `false`
          withMissingCredentialFallbackEnabled(missingCredentialFallbackEnabled): { selfservice+: { methods+: { code+: { config+: { missing_credential_fallback_enabled: missingCredentialFallbackEnabled } } } } },
        },
        // Code Configuration: Additional configuration for the code strategy.
        withConfig(config): { selfservice+: { methods+: { code+: { config: config } } } },
        // Code Configuration: Additional configuration for the code strategy.
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { code+: { config+: config } } } },
        // Enables Code Method
        //
        // Default: `true`
        withEnabled(enabled): { selfservice+: { methods+: { code+: { enabled: enabled } } } },
        // Enables login flows code method to fulfil MFA requests
        //
        // Default: `false`
        withMfaEnabled(mfaEnabled): { selfservice+: { methods+: { code+: { mfa_enabled: mfaEnabled } } } },
        // Enables login and registration with the code method.: If set to true, code.enabled will be set to true as well.
        //
        // Default: `false`
        withPasswordlessEnabled(passwordlessEnabled): { selfservice+: { methods+: { code+: { passwordless_enabled: passwordlessEnabled } } } },
      },
      link: {
        // Link Configuration: Additional configuration for the link strategy.
        config: {
          // Override the base URL which should be used as the base for recovery and verification links.
          withBaseUrl(baseUrl): { selfservice+: { methods+: { link+: { config+: { base_url: baseUrl } } } } },
          // How long a link is valid for
          //
          // Default: `"1h"`
          withLifespan(lifespan): { selfservice+: { methods+: { link+: { config+: { lifespan: lifespan } } } } },
        },
        // Link Configuration: Additional configuration for the link strategy.
        withConfig(config): { selfservice+: { methods+: { link+: { config: config } } } },
        // Link Configuration: Additional configuration for the link strategy.
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { link+: { config+: config } } } },
        // Enables Link Method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { link+: { enabled: enabled } } } },
      },
      lookupSecret: {
        // Enables the lookup secret method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { lookup_secret+: { enabled: enabled } } } },
      },
      // Specify OpenID Connect and OAuth2 Configuration
      oidc: {
        config: {
          // Transforms each element using the function f.
          mapProviders(f): { selfservice+: { methods+: { oidc+: { config+: { providers: std.map(f, super.providers) } } } } },
          // Helpers to construct a single item of `providers`.
          //
          // OpenID Connect and OAuth2 Providers: A list and configuration of OAuth2 and OpenID Connect providers Ory Kratos should integrate with.
          providers: {
            // Transforms each element using the function f.
            mapAdditionalIdTokenAudiences(f): { additional_id_token_audiences: std.map(f, super.additional_id_token_audiences) },
            // Transforms each element using the function f.
            mapScope(f): { scope: std.map(f, super.scope) },
            // Account linking mode: Controls how account conflicts are resolved for this provider. `confirm_with_existing_credential` (default) requires the user to verify their identity with an existing credential. `automatic` silently links accounts if the provider verifies email ownership. This is only effective in the Ory Network.
            //
            // Allowed values: `"confirm_with_existing_credential"`, `"automatic"`
            //
            // Default: `"confirm_with_existing_credential"`
            withAccountLinkingMode(accountLinkingMode): { account_linking_mode: accountLinkingMode },
            // Additional client ids allowed when using ID token submission
            withAdditionalIdTokenAudiences(additionalIdTokenAudiences): { additional_id_token_audiences: if std.isArray(v=additionalIdTokenAudiences) then additionalIdTokenAudiences else [additionalIdTokenAudiences] },
            // Additional client ids allowed when using ID token submission
            //
            // **Note:** This function appends passed data to existing values
            withAdditionalIdTokenAudiencesMixin(additionalIdTokenAudiences): { additional_id_token_audiences+: if std.isArray(v=additionalIdTokenAudiences) then additionalIdTokenAudiences else [additionalIdTokenAudiences] },
            // Sign In with Apple Private Key needed for generating a JWT token for client secret
            withApplePrivateKey(applePrivateKey): { apple_private_key: applePrivateKey },
            // Sign In with Apple Private Key Identifier needed for generating a JWT token for client secret
            withApplePrivateKeyId(applePrivateKeyId): { apple_private_key_id: applePrivateKeyId },
            // Apple Developer Team ID needed for generating a JWT token for client secret
            withAppleTeamId(appleTeamId): { apple_team_id: appleTeamId },
            withAuthUrl(authUrl): { auth_url: authUrl },
            // Claims source: Can be either `userinfo` (calls the userinfo endpoint to get the claims) or `id_token` (takes the claims from the id token). It defaults to `id_token`
            //
            // Allowed values: `"id_token"`, `"userinfo"`
            //
            // Default: `"id_token"`
            withClaimsSource(claimsSource): { claims_source: claimsSource },
            withClientId(clientId): { client_id: clientId },
            withClientSecret(clientSecret): { client_secret: clientSecret },
            // Federation Configuration URL: The URL where the FedCM IdP configuration is located for the provider. This is only effective in the Ory Network.
            withFedcmConfigUrl(fedcmConfigUrl): { fedcm_config_url: fedcmConfigUrl },
            withId(id): { id: id },
            withIssuerUrl(issuerUrl): { issuer_url: issuerUrl },
            // Optional string which will be used when generating labels for UI buttons.
            withLabel(label): { label: label },
            // Jsonnet Mapper URL: The URL where the jsonnet source is located for mapping the provider's data to Ory Kratos data.
            withMapperUrl(mapperUrl): { mapper_url: mapperUrl },
            // The Azure AD Tenant to use for authentication.
            withMicrosoftTenant(microsoftTenant): { microsoft_tenant: microsoftTenant },
            // NetID Token Origin Header: Contains the orgin header to be used when exchanging a NetID FedCM token for an ID token
            withNetIdTokenOriginHeader(netIdTokenOriginHeader): { net_id_token_origin_header: netIdTokenOriginHeader },
            // Organization ID: The ID of the organization that this provider belongs to. Only effective in the Ory Network.
            withOrganizationId(organizationId): { organization_id: organizationId },
            // PKCE controls if the OpenID Connect OAuth2 flow should use PKCE (Proof Key for Code Exchange). IMPORTANT: If you set this to `force`, you must whitelist a different return URL for your OAuth2 client in the provider's configuration. Instead of <base-url>/self-service/methods/oidc/callback/<provider>, you must use <base-url>/self-service/methods/oidc/callback
            //
            // Allowed values: `"auto"`, `"never"`, `"force"`
            //
            // Default: `"auto"`
            withPkce(pkce): { pkce: pkce },
            // Provider: Can be one of github, github-app, gitlab, generic, google, microsoft, discord, salesforce, slack, facebook, auth0, vk, yandex, apple, spotify, netid, dingtalk, patreon, amazon.
            //
            // Allowed values: `"github"`, `"github-app"`, `"gitlab"`, `"generic"`, `"google"`, `"microsoft"`, `"discord"`, `"salesforce"`, `"slack"`, `"facebook"`, `"auth0"`, `"vk"`, `"yandex"`, `"apple"`, `"spotify"`, `"netid"`, `"dingtalk"`, `"patreon"`, `"line"`, `"linkedin"`, `"linkedin_v2"`, `"lark"`, `"x"`, `"fedcm-test"`, `"amazon"`, `"uaepass"`
            withProvider(provider): { provider: provider },
            // The OpenID Connect claims and optionally their properties which should be included in the id_token or returned from the UserInfo Endpoint.
            withRequestedClaims(requestedClaims): { requested_claims: requestedClaims },
            // The OpenID Connect claims and optionally their properties which should be included in the id_token or returned from the UserInfo Endpoint.
            //
            // **Note:** This function merges passed data with existing values
            withRequestedClaimsMixin(requestedClaims): { requested_claims+: requestedClaims },
            withScope(scope): { scope: if std.isArray(v=scope) then scope else [scope] },
            // **Note:** This function appends passed data to existing values
            withScopeMixin(scope): { scope+: if std.isArray(v=scope) then scope else [scope] },
            // Microsoft subject source: Controls which source the subject identifier is taken from by microsoft provider. If set to `userinfo` (the default) then the identifier is taken from the `sub` field of OIDC ID token or data received from `/userinfo` standard OIDC endpoint. If set to `me` then the `id` field of data structure received from `https://graph.microsoft.com/v1.0/me` is taken as an identifier. If the value is `oid` then the the oid (Object ID) is taken to identify users across different services.
            //
            // Allowed values: `"userinfo"`, `"me"`, `"oid"`
            //
            // Default: `"userinfo"`
            withSubjectSource(subjectSource): { subject_source: subjectSource },
            withTokenUrl(tokenUrl): { token_url: tokenUrl },
          },
          // Base URL for OAuth2 Redirect URIs: Can be used to modify the base URL for OAuth2 Redirect URLs. If unset, the Public Base URL will be used.
          withBaseRedirectUri(baseRedirectUri): { selfservice+: { methods+: { oidc+: { config+: { base_redirect_uri: baseRedirectUri } } } } },
          // OpenID Connect and OAuth2 Providers: A list and configuration of OAuth2 and OpenID Connect providers Ory Kratos should integrate with.
          withProviders(providers): { selfservice+: { methods+: { oidc+: { config+: { providers: if std.isArray(v=providers) then providers else [providers] } } } } },
          // OpenID Connect and OAuth2 Providers: A list and configuration of OAuth2 and OpenID Connect providers Ory Kratos should integrate with.
          //
          // **Note:** This function appends passed data to existing values
          withProvidersMixin(providers): { selfservice+: { methods+: { oidc+: { config+: { providers+: if std.isArray(v=providers) then providers else [providers] } } } } },
        },
        withConfig(config): { selfservice+: { methods+: { oidc+: { config: config } } } },
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { oidc+: { config+: config } } } },
        // Enables OpenID Connect Method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { oidc+: { enabled: enabled } } } },
      },
      passkey: {
        // Passkey Configuration
        config: {
          // Relying Party (RP) Config
          rp: {
            // Transforms each element using the function f.
            mapOrigins(f): { selfservice+: { methods+: { passkey+: { config+: { rp+: { origins: std.map(f, super.origins) } } } } } },
            // Relying Party Display Name: A name to help the user identify this RP.
            withDisplayName(displayName): { selfservice+: { methods+: { passkey+: { config+: { rp+: { display_name: displayName } } } } } },
            // Relying Party Identifier: The id must be a subset of the domain currently in the browser.
            withId(id): { selfservice+: { methods+: { passkey+: { config+: { rp+: { id: id } } } } } },
            // Relying Party Origins: A list of explicit RP origins. If left empty, this defaults to either `origin` or `id`, prepended with the current protocol schema (HTTP or HTTPS).
            withOrigins(origins): { selfservice+: { methods+: { passkey+: { config+: { rp+: { origins: if std.isArray(v=origins) then origins else [origins] } } } } } },
            // Relying Party Origins: A list of explicit RP origins. If left empty, this defaults to either `origin` or `id`, prepended with the current protocol schema (HTTP or HTTPS).
            //
            // **Note:** This function appends passed data to existing values
            withOriginsMixin(origins): { selfservice+: { methods+: { passkey+: { config+: { rp+: { origins+: if std.isArray(v=origins) then origins else [origins] } } } } } },
          },
          // Relying Party (RP) Config
          withRp(rp): { selfservice+: { methods+: { passkey+: { config+: { rp: rp } } } } },
          // Relying Party (RP) Config
          //
          // **Note:** This function merges passed data with existing values
          withRpMixin(rp): { selfservice+: { methods+: { passkey+: { config+: { rp+: rp } } } } },
        },
        // Passkey Configuration
        withConfig(config): { selfservice+: { methods+: { passkey+: { config: config } } } },
        // Passkey Configuration
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { passkey+: { config+: config } } } },
        // Enables the Passkey method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { passkey+: { enabled: enabled } } } },
      },
      password: {
        // Password Configuration: Define how passwords are validated.
        config: {
          migrateHook: {
            config: {
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              auth: {
                config: {
                  // How the api key should be transferred
                  //
                  // Allowed values: `"header"`, `"cookie"`
                  withIn(in_): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { config+: { 'in': in_ } } } } } } } } },
                  // The name of the api key
                  withName(name): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { config+: { name: name } } } } } } } } },
                  // The value of the api key
                  withValue(value): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { config+: { value: value } } } } } } } } },
                },
                withConfig(config): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { config: config } } } } } } } },
                // **Note:** This function merges passed data with existing values
                withConfigMixin(config): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { config+: config } } } } } } } },
                // Allowed values: `"api_key"`
                withType(type): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: { type: type } } } } } } } },
              },
              withAdditionalProperties(additionalProperties): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { additionalProperties: additionalProperties } } } } } } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              withAuth(auth): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth: auth } } } } } } },
              // Auth mechanisms: Define which auth mechanism the Web-Hook should use
              //
              // **Note:** This function merges passed data with existing values
              withAuthMixin(auth): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { auth+: auth } } } } } } },
              // URI pointing to the jsonnet template used for payload generation. Only used for those HTTP methods, which support HTTP body payloads
              withBody(body): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { body: body } } } } } } },
              // Emit tracing events for this hook on delivery or error
              //
              // Default: `true`
              withEmitAnalyticsEvent(emitAnalyticsEvent): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { emit_analytics_event: emitAnalyticsEvent } } } } } } },
              // The HTTP headers that must be applied to the password migration hook.
              withHeaders(headers): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { headers: headers } } } } } } },
              // The HTTP headers that must be applied to the password migration hook.
              //
              // **Note:** This function merges passed data with existing values
              withHeadersMixin(headers): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { headers+: headers } } } } } } },
              // The HTTP method to use (GET, POST, etc).
              //
              // Allowed values: `"POST"`
              //
              // Default: `"POST"`
              withMethod(method): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { method: method } } } } } } },
              // The URL the password migration hook should call
              withUrl(url): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: { url: url } } } } } } },
            },
            withConfig(config): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config: config } } } } } },
            // **Note:** This function merges passed data with existing values
            withConfigMixin(config): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { config+: config } } } } } },
            // Enable Password Migration: If set to true will enable password migration.
            //
            // Default: `false`
            withEnabled(enabled): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: { enabled: enabled } } } } } },
          },
          // Enable the HaveIBeenPwned API: If set to false the password validation does not utilize the Have I Been Pwnd API.
          //
          // Default: `true`
          withHaveibeenpwnedEnabled(haveibeenpwnedEnabled): { selfservice+: { methods+: { password+: { config+: { haveibeenpwned_enabled: haveibeenpwnedEnabled } } } } },
          // Custom haveibeenpwned host: Allows changing the default HIBP host to a self hosted version.
          //
          // Default: `"api.pwnedpasswords.com"`
          withHaveibeenpwnedHost(haveibeenpwnedHost): { selfservice+: { methods+: { password+: { config+: { haveibeenpwned_host: haveibeenpwnedHost } } } } },
          // Enable password-identifier similarity check: If set to false the password validation does not check for similarity between the password and the user identifier.
          //
          // Default: `true`
          withIdentifierSimilarityCheckEnabled(identifierSimilarityCheckEnabled): { selfservice+: { methods+: { password+: { config+: { identifier_similarity_check_enabled: identifierSimilarityCheckEnabled } } } } },
          // Ignore Lookup Network Errors: If set to false the password validation fails when the network or the Have I Been Pwnd API is down.
          //
          // Default: `true`
          withIgnoreNetworkErrors(ignoreNetworkErrors): { selfservice+: { methods+: { password+: { config+: { ignore_network_errors: ignoreNetworkErrors } } } } },
          // Allow Password Breaches: Defines how often a password may have been breached before it is rejected.
          //
          // Default: `0`
          withMaxBreaches(maxBreaches): { selfservice+: { methods+: { password+: { config+: { max_breaches: maxBreaches } } } } },
          withMigrateHook(migrateHook): { selfservice+: { methods+: { password+: { config+: { migrate_hook: migrateHook } } } } },
          // **Note:** This function merges passed data with existing values
          withMigrateHookMixin(migrateHook): { selfservice+: { methods+: { password+: { config+: { migrate_hook+: migrateHook } } } } },
          // Minimum Password Length: Defines the minimum length of the password.
          //
          // Default: `8`
          withMinPasswordLength(minPasswordLength): { selfservice+: { methods+: { password+: { config+: { min_password_length: minPasswordLength } } } } },
        },
        // Password Configuration: Define how passwords are validated.
        withConfig(config): { selfservice+: { methods+: { password+: { config: config } } } },
        // Password Configuration: Define how passwords are validated.
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { password+: { config+: config } } } },
        // Enables Username/Email and Password Method
        //
        // Default: `true`
        withEnabled(enabled): { selfservice+: { methods+: { password+: { enabled: enabled } } } },
      },
      profile: {
        // Enables Profile Management Method
        //
        // Default: `true`
        withEnabled(enabled): { selfservice+: { methods+: { profile+: { enabled: enabled } } } },
      },
      totp: {
        // TOTP Configuration
        config: {
          // TOTP Issuer: The issuer (e.g. a domain name) will be shown in the TOTP app (e.g. Google Authenticator). It helps the user differentiate between different codes.
          withIssuer(issuer): { selfservice+: { methods+: { totp+: { config+: { issuer: issuer } } } } },
        },
        // TOTP Configuration
        withConfig(config): { selfservice+: { methods+: { totp+: { config: config } } } },
        // TOTP Configuration
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { totp+: { config+: config } } } },
        // Enables the TOTP method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { totp+: { enabled: enabled } } } },
      },
      webauthn: {
        // WebAuthn Configuration
        config: {
          // Relying Party (RP) Config
          rp: {
            // Transforms each element using the function f.
            mapOrigins(f): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { origins: std.map(f, super.origins) } } } } } },
            // Relying Party Display Name: An name to help the user identify this RP.
            withDisplayName(displayName): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { display_name: displayName } } } } } },
            // Relying Party Icon: An icon to help the user identify this RP.
            withIcon(icon): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { icon: icon } } } } } },
            // Relying Party Identifier: The id must be a subset of the domain currently in the browser.
            withId(id): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { id: id } } } } } },
            // Relying Party Origin: An explicit RP origin. If left empty, this defaults to `id`, prepended with the current protocol schema (HTTP or HTTPS).
            withOrigin(origin): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { origin: origin } } } } } },
            // Relying Party Origins: A list of explicit RP origins. If left empty, this defaults to either `origin` or `id`, prepended with the current protocol schema (HTTP or HTTPS).
            withOrigins(origins): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { origins: if std.isArray(v=origins) then origins else [origins] } } } } } },
            // Relying Party Origins: A list of explicit RP origins. If left empty, this defaults to either `origin` or `id`, prepended with the current protocol schema (HTTP or HTTPS).
            //
            // **Note:** This function appends passed data to existing values
            withOriginsMixin(origins): { selfservice+: { methods+: { webauthn+: { config+: { rp+: { origins+: if std.isArray(v=origins) then origins else [origins] } } } } } },
          },
          // Use For Passwordless Flows: If enabled will have the effect that WebAuthn is used for passwordless flows (as a first factor) and not for multi-factor set ups. With this set to true, users will see an option to sign up with WebAuthn on the registration screen.
          withPasswordless(passwordless): { selfservice+: { methods+: { webauthn+: { config+: { passwordless: passwordless } } } } },
          // Relying Party (RP) Config
          withRp(rp): { selfservice+: { methods+: { webauthn+: { config+: { rp: rp } } } } },
          // Relying Party (RP) Config
          //
          // **Note:** This function merges passed data with existing values
          withRpMixin(rp): { selfservice+: { methods+: { webauthn+: { config+: { rp+: rp } } } } },
        },
        // WebAuthn Configuration
        withConfig(config): { selfservice+: { methods+: { webauthn+: { config: config } } } },
        // WebAuthn Configuration
        //
        // **Note:** This function merges passed data with existing values
        withConfigMixin(config): { selfservice+: { methods+: { webauthn+: { config+: config } } } },
        // Enables the WebAuthn method
        //
        // Default: `false`
        withEnabled(enabled): { selfservice+: { methods+: { webauthn+: { enabled: enabled } } } },
      },
      // Single Sign-On for B2B allows your customers to bring their own (workforce) identity server (e.g. OneLogin). This feature is not available in the open source licensed code.
      withB2b(b2b): { selfservice+: { methods+: { b2b: b2b } } },
      // Single Sign-On for B2B allows your customers to bring their own (workforce) identity server (e.g. OneLogin). This feature is not available in the open source licensed code.
      //
      // **Note:** This function merges passed data with existing values
      withB2bMixin(b2b): { selfservice+: { methods+: { b2b+: b2b } } },
      withCode(code): { selfservice+: { methods+: { code: code } } },
      // **Note:** This function merges passed data with existing values
      withCodeMixin(code): { selfservice+: { methods+: { code+: code } } },
      withLink(link): { selfservice+: { methods+: { link: link } } },
      // **Note:** This function merges passed data with existing values
      withLinkMixin(link): { selfservice+: { methods+: { link+: link } } },
      withLookupSecret(lookupSecret): { selfservice+: { methods+: { lookup_secret: lookupSecret } } },
      // **Note:** This function merges passed data with existing values
      withLookupSecretMixin(lookupSecret): { selfservice+: { methods+: { lookup_secret+: lookupSecret } } },
      // Specify OpenID Connect and OAuth2 Configuration
      withOidc(oidc): { selfservice+: { methods+: { oidc: oidc } } },
      // Specify OpenID Connect and OAuth2 Configuration
      //
      // **Note:** This function merges passed data with existing values
      withOidcMixin(oidc): { selfservice+: { methods+: { oidc+: oidc } } },
      withPasskey(passkey): { selfservice+: { methods+: { passkey: passkey } } },
      // **Note:** This function merges passed data with existing values
      withPasskeyMixin(passkey): { selfservice+: { methods+: { passkey+: passkey } } },
      withPassword(password): { selfservice+: { methods+: { password: password } } },
      // **Note:** This function merges passed data with existing values
      withPasswordMixin(password): { selfservice+: { methods+: { password+: password } } },
      withProfile(profile): { selfservice+: { methods+: { profile: profile } } },
      // **Note:** This function merges passed data with existing values
      withProfileMixin(profile): { selfservice+: { methods+: { profile+: profile } } },
      withTotp(totp): { selfservice+: { methods+: { totp: totp } } },
      // **Note:** This function merges passed data with existing values
      withTotpMixin(totp): { selfservice+: { methods+: { totp+: totp } } },
      withWebauthn(webauthn): { selfservice+: { methods+: { webauthn: webauthn } } },
      // **Note:** This function merges passed data with existing values
      withWebauthnMixin(webauthn): { selfservice+: { methods+: { webauthn+: webauthn } } },
    },
    // Allowed Return To URLs: List of URLs that are allowed to be redirected to. A redirection request is made by appending `?return_to=...` to Login, Registration, and other self-service flows.
    withAllowedReturnUrls(allowedReturnUrls): { selfservice+: { allowed_return_urls: if std.isArray(v=allowedReturnUrls) then allowedReturnUrls else [allowedReturnUrls] } },
    // Allowed Return To URLs: List of URLs that are allowed to be redirected to. A redirection request is made by appending `?return_to=...` to Login, Registration, and other self-service flows.
    //
    // **Note:** This function appends passed data to existing values
    withAllowedReturnUrlsMixin(allowedReturnUrls): { selfservice+: { allowed_return_urls+: if std.isArray(v=allowedReturnUrls) then allowedReturnUrls else [allowedReturnUrls] } },
    // Redirect browsers to set URL per default: Ory Kratos redirects to this URL per default on completion of self-service flows and other browser interaction. Read this [article for more information on browser redirects](https://www.ory.sh/kratos/docs/concepts/browser-redirect-flow-completion).
    withDefaultBrowserReturnUrl(defaultBrowserReturnUrl): { selfservice+: { default_browser_return_url: defaultBrowserReturnUrl } },
    withFlows(flows): { selfservice+: { flows: flows } },
    // **Note:** This function merges passed data with existing values
    withFlowsMixin(flows): { selfservice+: { flows+: flows } },
    withMethods(methods): { selfservice+: { methods: methods } },
    // **Note:** This function merges passed data with existing values
    withMethodsMixin(methods): { selfservice+: { methods+: methods } },
  },
  serve: {
    admin: {
      requestLog: {
        // Disable health endpoints request logging: Disable request logging for /health/alive and /health/ready endpoints
        //
        // Default: `false`
        withDisableForHealth(disableForHealth): { serve+: { admin+: { request_log+: { disable_for_health: disableForHealth } } } },
      },
      // Sets the permissions of the unix socket
      socket: {
        // Group of unix socket. If empty, the group will be the primary group of the user running Kratos.
        //
        // Default: `""`
        withGroup(group): { serve+: { admin+: { socket+: { group: group } } } },
        // Mode of unix socket in numeric form
        //
        // Default: `493`
        withMode(mode): { serve+: { admin+: { socket+: { mode: mode } } } },
        // Owner of unix socket. If empty, the owner will be the user running Kratos.
        //
        // Default: `""`
        withOwner(owner): { serve+: { admin+: { socket+: { owner: owner } } } },
      },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      tls: {
        // TLS Certificate (PEM)
        cert: {
          // Base64 Encoded Inline: The base64 string of the PEM-encoded file content. Can be generated using for example `base64 -i path/to/file.pem`.
          withBase64(base64): { serve+: { admin+: { tls+: { cert+: { base64: base64 } } } } },
          // Path to PEM-encoded Fle
          withPath(path): { serve+: { admin+: { tls+: { cert+: { path: path } } } } },
        },
        // Private Key (PEM)
        key: {
          // Base64 Encoded Inline: The base64 string of the PEM-encoded file content. Can be generated using for example `base64 -i path/to/file.pem`.
          withBase64(base64): { serve+: { admin+: { tls+: { key+: { base64: base64 } } } } },
          // Path to PEM-encoded Fle
          withPath(path): { serve+: { admin+: { tls+: { key+: { path: path } } } } },
        },
        // TLS Certificate (PEM)
        withCert(cert): { serve+: { admin+: { tls+: { cert: cert } } } },
        // TLS Certificate (PEM)
        //
        // **Note:** This function merges passed data with existing values
        withCertMixin(cert): { serve+: { admin+: { tls+: { cert+: cert } } } },
        // Private Key (PEM)
        withKey(key): { serve+: { admin+: { tls+: { key: key } } } },
        // Private Key (PEM)
        //
        // **Note:** This function merges passed data with existing values
        withKeyMixin(key): { serve+: { admin+: { tls+: { key+: key } } } },
      },
      // Admin Base URL: The URL where the admin endpoint is exposed at.
      withBaseUrl(baseUrl): { serve+: { admin+: { base_url: baseUrl } } },
      // Admin Host: The host (interface) kratos' admin endpoint listens on.
      //
      // Default: `"0.0.0.0"`
      withHost(host): { serve+: { admin+: { host: host } } },
      // Admin Port: The port kratos' admin endpoint listens on.
      //
      // Default: `4434`
      withPort(port): { serve+: { admin+: { port: port } } },
      withRequestLog(requestLog): { serve+: { admin+: { request_log: requestLog } } },
      // **Note:** This function merges passed data with existing values
      withRequestLogMixin(requestLog): { serve+: { admin+: { request_log+: requestLog } } },
      // Sets the permissions of the unix socket
      withSocket(socket): { serve+: { admin+: { socket: socket } } },
      // Sets the permissions of the unix socket
      //
      // **Note:** This function merges passed data with existing values
      withSocketMixin(socket): { serve+: { admin+: { socket+: socket } } },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      withTls(tls): { serve+: { admin+: { tls: tls } } },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      //
      // **Note:** This function merges passed data with existing values
      withTlsMixin(tls): { serve+: { admin+: { tls+: tls } } },
    },
    public: {
      // Configures Cross Origin Resource Sharing for public endpoints.
      cors: {
        // Transforms each element using the function f.
        mapAllowedHeaders(f): { serve+: { public+: { cors+: { allowed_headers: std.map(f, super.allowed_headers) } } } },
        // Transforms each element using the function f.
        mapAllowedMethods(f): { serve+: { public+: { cors+: { allowed_methods: std.map(f, super.allowed_methods) } } } },
        // Transforms each element using the function f.
        mapAllowedOrigins(f): { serve+: { public+: { cors+: { allowed_origins: std.map(f, super.allowed_origins) } } } },
        // Transforms each element using the function f.
        mapExposedHeaders(f): { serve+: { public+: { cors+: { exposed_headers: std.map(f, super.exposed_headers) } } } },
        // Sets whether the request can include user credentials like cookies, HTTP authentication or client side SSL certificates.
        //
        // Default: `true`
        withAllowCredentials(allowCredentials): { serve+: { public+: { cors+: { allow_credentials: allowCredentials } } } },
        // A list of non simple headers the client is allowed to use with cross-domain requests.
        //
        // Default: `["Authorization","Content-Type","Max-Age","X-Session-Token","X-XSRF-TOKEN","X-CSRF-TOKEN"]`
        withAllowedHeaders(allowedHeaders): { serve+: { public+: { cors+: { allowed_headers: if std.isArray(v=allowedHeaders) then allowedHeaders else [allowedHeaders] } } } },
        // A list of non simple headers the client is allowed to use with cross-domain requests.
        //
        // Default: `["Authorization","Content-Type","Max-Age","X-Session-Token","X-XSRF-TOKEN","X-CSRF-TOKEN"]`
        //
        // **Note:** This function appends passed data to existing values
        withAllowedHeadersMixin(allowedHeaders): { serve+: { public+: { cors+: { allowed_headers+: if std.isArray(v=allowedHeaders) then allowedHeaders else [allowedHeaders] } } } },
        // A list of HTTP methods the user agent is allowed to use with cross-domain requests.
        //
        // Default: `["POST","GET","PUT","PATCH","DELETE"]`
        withAllowedMethods(allowedMethods): { serve+: { public+: { cors+: { allowed_methods: if std.isArray(v=allowedMethods) then allowedMethods else [allowedMethods] } } } },
        // A list of HTTP methods the user agent is allowed to use with cross-domain requests.
        //
        // Default: `["POST","GET","PUT","PATCH","DELETE"]`
        //
        // **Note:** This function appends passed data to existing values
        withAllowedMethodsMixin(allowedMethods): { serve+: { public+: { cors+: { allowed_methods+: if std.isArray(v=allowedMethods) then allowedMethods else [allowedMethods] } } } },
        // A list of origins a cross-domain request can be executed from. If the special * value is present in the list, all origins will be allowed. An origin may contain a wildcard (*) to replace 0 or more characters (i.e.: http://*.domain.com). Only one wildcard can be used per origin.
        //
        // Default: `["*"]`
        withAllowedOrigins(allowedOrigins): { serve+: { public+: { cors+: { allowed_origins: if std.isArray(v=allowedOrigins) then allowedOrigins else [allowedOrigins] } } } },
        // A list of origins a cross-domain request can be executed from. If the special * value is present in the list, all origins will be allowed. An origin may contain a wildcard (*) to replace 0 or more characters (i.e.: http://*.domain.com). Only one wildcard can be used per origin.
        //
        // Default: `["*"]`
        //
        // **Note:** This function appends passed data to existing values
        withAllowedOriginsMixin(allowedOrigins): { serve+: { public+: { cors+: { allowed_origins+: if std.isArray(v=allowedOrigins) then allowedOrigins else [allowedOrigins] } } } },
        // Adds additional log output to debug server side CORS issues.
        //
        // Default: `false`
        withDebug(debug): { serve+: { public+: { cors+: { debug: debug } } } },
        // Sets whether CORS is enabled.
        //
        // Default: `false`
        withEnabled(enabled): { serve+: { public+: { cors+: { enabled: enabled } } } },
        // Sets which headers are safe to expose to the API of a CORS API specification.
        //
        // Default: `["Content-Type"]`
        withExposedHeaders(exposedHeaders): { serve+: { public+: { cors+: { exposed_headers: if std.isArray(v=exposedHeaders) then exposedHeaders else [exposedHeaders] } } } },
        // Sets which headers are safe to expose to the API of a CORS API specification.
        //
        // Default: `["Content-Type"]`
        //
        // **Note:** This function appends passed data to existing values
        withExposedHeadersMixin(exposedHeaders): { serve+: { public+: { cors+: { exposed_headers+: if std.isArray(v=exposedHeaders) then exposedHeaders else [exposedHeaders] } } } },
        // Sets how long (in seconds) the results of a preflight request can be cached. If set to 0, every request is preceded by a preflight request.
        //
        // Default: `0`
        withMaxAge(maxAge): { serve+: { public+: { cors+: { max_age: maxAge } } } },
        // TODO
        //
        // Default: `false`
        withOptionsPassthrough(optionsPassthrough): { serve+: { public+: { cors+: { options_passthrough: optionsPassthrough } } } },
      },
      requestLog: {
        // Disable health endpoints request logging: Disable request logging for /health/alive and /health/ready endpoints
        //
        // Default: `false`
        withDisableForHealth(disableForHealth): { serve+: { public+: { request_log+: { disable_for_health: disableForHealth } } } },
      },
      // Sets the permissions of the unix socket
      socket: {
        // Group of unix socket. If empty, the group will be the primary group of the user running Kratos.
        //
        // Default: `""`
        withGroup(group): { serve+: { public+: { socket+: { group: group } } } },
        // Mode of unix socket in numeric form
        //
        // Default: `493`
        withMode(mode): { serve+: { public+: { socket+: { mode: mode } } } },
        // Owner of unix socket. If empty, the owner will be the user running Kratos.
        //
        // Default: `""`
        withOwner(owner): { serve+: { public+: { socket+: { owner: owner } } } },
      },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      tls: {
        // TLS Certificate (PEM)
        cert: {
          // Base64 Encoded Inline: The base64 string of the PEM-encoded file content. Can be generated using for example `base64 -i path/to/file.pem`.
          withBase64(base64): { serve+: { public+: { tls+: { cert+: { base64: base64 } } } } },
          // Path to PEM-encoded Fle
          withPath(path): { serve+: { public+: { tls+: { cert+: { path: path } } } } },
        },
        // Private Key (PEM)
        key: {
          // Base64 Encoded Inline: The base64 string of the PEM-encoded file content. Can be generated using for example `base64 -i path/to/file.pem`.
          withBase64(base64): { serve+: { public+: { tls+: { key+: { base64: base64 } } } } },
          // Path to PEM-encoded Fle
          withPath(path): { serve+: { public+: { tls+: { key+: { path: path } } } } },
        },
        // TLS Certificate (PEM)
        withCert(cert): { serve+: { public+: { tls+: { cert: cert } } } },
        // TLS Certificate (PEM)
        //
        // **Note:** This function merges passed data with existing values
        withCertMixin(cert): { serve+: { public+: { tls+: { cert+: cert } } } },
        // Private Key (PEM)
        withKey(key): { serve+: { public+: { tls+: { key: key } } } },
        // Private Key (PEM)
        //
        // **Note:** This function merges passed data with existing values
        withKeyMixin(key): { serve+: { public+: { tls+: { key+: key } } } },
      },
      // Base URL: The URL where the endpoint is exposed at. This domain is used to generate redirects, form URLs, and more.
      withBaseUrl(baseUrl): { serve+: { public+: { base_url: baseUrl } } },
      // Configures Cross Origin Resource Sharing for public endpoints.
      withCors(cors): { serve+: { public+: { cors: cors } } },
      // Configures Cross Origin Resource Sharing for public endpoints.
      //
      // **Note:** This function merges passed data with existing values
      withCorsMixin(cors): { serve+: { public+: { cors+: cors } } },
      // Public Host: The host (interface) kratos' public endpoint listens on.
      //
      // Default: `"0.0.0.0"`
      withHost(host): { serve+: { public+: { host: host } } },
      // Public Port: The port kratos' public endpoint listens on.
      //
      // Default: `4433`
      withPort(port): { serve+: { public+: { port: port } } },
      withRequestLog(requestLog): { serve+: { public+: { request_log: requestLog } } },
      // **Note:** This function merges passed data with existing values
      withRequestLogMixin(requestLog): { serve+: { public+: { request_log+: requestLog } } },
      // Sets the permissions of the unix socket
      withSocket(socket): { serve+: { public+: { socket: socket } } },
      // Sets the permissions of the unix socket
      //
      // **Note:** This function merges passed data with existing values
      withSocketMixin(socket): { serve+: { public+: { socket+: socket } } },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      withTls(tls): { serve+: { public+: { tls: tls } } },
      // Configure HTTP over TLS (HTTPS). All options can also be set using environment variables by replacing dots (`.`) with underscores (`_`) and uppercasing the key. For example, `some.prefix.tls.key.path` becomes `export SOME_PREFIX_TLS_KEY_PATH`. If all keys are left undefined, TLS will be disabled.
      //
      // **Note:** This function merges passed data with existing values
      withTlsMixin(tls): { serve+: { public+: { tls+: tls } } },
    },
    withAdmin(admin): { serve+: { admin: admin } },
    // **Note:** This function merges passed data with existing values
    withAdminMixin(admin): { serve+: { admin+: admin } },
    withPublic(public): { serve+: { public: public } },
    // **Note:** This function merges passed data with existing values
    withPublicMixin(public): { serve+: { public+: public } },
  },
  session: {
    cookie: {
      // Session Cookie Domain: Sets the session cookie domain. Useful when dealing with subdomains. Use with care! Overrides `cookies.domain`.
      withDomain(domain): { session+: { cookie+: { domain: domain } } },
      // Session Cookie Name: Sets the session cookie name. Use with care!
      //
      // Default: `"ory_kratos_session"`
      withName(name): { session+: { cookie+: { name: name } } },
      // Session Cookie Path: Sets the session cookie path. Use with care! Overrides `cookies.path`.
      withPath(path): { session+: { cookie+: { path: path } } },
      // Make Session Cookie Persistent: If set to true will persist the cookie in the end-user's browser using the `max-age` parameter which is set to the `session.lifespan` value. Persistent cookies are not deleted when the browser is closed (e.g. on reboot or alt+f4). This option affects the Ory OAuth2 and OpenID Provider's remember feature as well.
      //
      // Default: `true`
      withPersistent(persistent): { session+: { cookie+: { persistent: persistent } } },
      // Session Cookie SameSite Configuration: Sets the session cookie SameSite. Overrides `cookies.same_site`.
      //
      // Allowed values: `"Strict"`, `"Lax"`, `"None"`
      withSameSite(sameSite): { session+: { cookie+: { same_site: sameSite } } },
      // Session Cookie Secure Flag: Sets the session secure flag. If unset, defaults to !dev mode.
      withSecure(secure): { session+: { cookie+: { secure: secure } } },
    },
    // WhoAmI / ToSession Settings: Control how the `/sessions/whoami` endpoint is behaving.
    whoami: {
      // Tokenizer configuration: Configure the tokenizer, responsible for converting a session into a token format such as JWT.
      tokenizer: {
        // Tokenizer templates: A list of different templates that govern how a session is converted to a token format.
        withTemplates(templates): { session+: { whoami+: { tokenizer+: { templates: templates } } } },
        // Tokenizer templates: A list of different templates that govern how a session is converted to a token format.
        //
        // **Note:** This function merges passed data with existing values
        withTemplatesMixin(templates): { session+: { whoami+: { tokenizer+: { templates+: templates } } } },
      },
      // Required Authenticator Assurance Level: Sets what Authenticator Assurance Level (used for 2FA) is required to access this feature. If set to `highest_available` then this endpoint requires the highest AAL the identity has set up. If set to `aal1` then the identity can access this feature without 2FA.
      //
      // Allowed values: `"aal1"`, `"highest_available"`
      //
      // Default: `"highest_available"`
      withRequiredAal(requiredAal): { session+: { whoami+: { required_aal: requiredAal } } },
      // Tokenizer configuration: Configure the tokenizer, responsible for converting a session into a token format such as JWT.
      withTokenizer(tokenizer): { session+: { whoami+: { tokenizer: tokenizer } } },
      // Tokenizer configuration: Configure the tokenizer, responsible for converting a session into a token format such as JWT.
      //
      // **Note:** This function merges passed data with existing values
      withTokenizerMixin(tokenizer): { session+: { whoami+: { tokenizer+: tokenizer } } },
    },
    withCookie(cookie): { session+: { cookie: cookie } },
    // **Note:** This function merges passed data with existing values
    withCookieMixin(cookie): { session+: { cookie+: cookie } },
    // Earliest Possible Session Extension: Sets when a session can be extended. Settings this value to `24h` will prevent the session from being extended before until 24 hours before it expires. This setting prevents excessive writes to the database. We highly recommend setting this value.
    withEarliestPossibleExtend(earliestPossibleExtend): { session+: { earliest_possible_extend: earliestPossibleExtend } },
    // Session Lifespan: Defines how long a session is active. Once that lifespan has been reached, the user needs to sign in again.
    //
    // Default: `"24h"`
    withLifespan(lifespan): { session+: { lifespan: lifespan } },
    // WhoAmI / ToSession Settings: Control how the `/sessions/whoami` endpoint is behaving.
    withWhoami(whoami): { session+: { whoami: whoami } },
    // WhoAmI / ToSession Settings: Control how the `/sessions/whoami` endpoint is behaving.
    //
    // **Note:** This function merges passed data with existing values
    withWhoamiMixin(whoami): { session+: { whoami+: whoami } },
  },
  // Configure distributed tracing using OpenTelemetry
  tracing: {
    providers: {
      // Configures the jaeger tracing backend.
      jaeger: {
        sampling: {
          // The address of jaeger-agent's HTTP sampling server
          withServerUrl(serverUrl): { tracing+: { providers+: { jaeger+: { sampling+: { server_url: serverUrl } } } } },
          // Trace Id ratio sample
          withTraceIdRatio(traceIdRatio): { tracing+: { providers+: { jaeger+: { sampling+: { trace_id_ratio: traceIdRatio } } } } },
        },
        // The address of the jaeger-agent where spans should be sent to.
        withLocalAgentAddress(localAgentAddress): { tracing+: { providers+: { jaeger+: { local_agent_address: localAgentAddress } } } },
        withSampling(sampling): { tracing+: { providers+: { jaeger+: { sampling: sampling } } } },
        // **Note:** This function merges passed data with existing values
        withSamplingMixin(sampling): { tracing+: { providers+: { jaeger+: { sampling+: sampling } } } },
      },
      // Configures the OTLP tracing backend.
      otlp: {
        sampling: {
          // Sampling ratio for spans.
          withSamplingRatio(samplingRatio): { tracing+: { providers+: { otlp+: { sampling+: { sampling_ratio: samplingRatio } } } } },
        },
        withAuthorizationHeader(authorizationHeader): { tracing+: { providers+: { otlp+: { authorization_header: authorizationHeader } } } },
        // Will use HTTP if set to true; defaults to HTTPS.
        withInsecure(insecure): { tracing+: { providers+: { otlp+: { insecure: insecure } } } },
        withSampling(sampling): { tracing+: { providers+: { otlp+: { sampling: sampling } } } },
        // **Note:** This function merges passed data with existing values
        withSamplingMixin(sampling): { tracing+: { providers+: { otlp+: { sampling+: sampling } } } },
        // The endpoint of the OTLP exporter (HTTP) where spans should be sent to.
        withServerUrl(serverUrl): { tracing+: { providers+: { otlp+: { server_url: serverUrl } } } },
      },
      // Configures the jaeger tracing backend.
      withJaeger(jaeger): { tracing+: { providers+: { jaeger: jaeger } } },
      // Configures the jaeger tracing backend.
      //
      // **Note:** This function merges passed data with existing values
      withJaegerMixin(jaeger): { tracing+: { providers+: { jaeger+: jaeger } } },
      // Configures the OTLP tracing backend.
      withOtlp(otlp): { tracing+: { providers+: { otlp: otlp } } },
      // Configures the OTLP tracing backend.
      //
      // **Note:** This function merges passed data with existing values
      withOtlpMixin(otlp): { tracing+: { providers+: { otlp+: otlp } } },
      // Configures the zipkin tracing backend.
      withZipkin(zipkin): { tracing+: { providers+: { zipkin: zipkin } } },
      // Configures the zipkin tracing backend.
      //
      // **Note:** This function merges passed data with existing values
      withZipkinMixin(zipkin): { tracing+: { providers+: { zipkin+: zipkin } } },
      // Configures the zipkin tracing backend.
      zipkin: {
        sampling: {
          // Sampling ratio for spans.
          withSamplingRatio(samplingRatio): { tracing+: { providers+: { zipkin+: { sampling+: { sampling_ratio: samplingRatio } } } } },
        },
        withSampling(sampling): { tracing+: { providers+: { zipkin+: { sampling: sampling } } } },
        // **Note:** This function merges passed data with existing values
        withSamplingMixin(sampling): { tracing+: { providers+: { zipkin+: { sampling+: sampling } } } },
        // The address of the Zipkin server where spans should be sent to.
        withServerUrl(serverUrl): { tracing+: { providers+: { zipkin+: { server_url: serverUrl } } } },
      },
    },
    // Specifies the deployment environment to use on the tracer.
    withDeploymentEnvironment(deploymentEnvironment): { tracing+: { deployment_environment: deploymentEnvironment } },
    // Set this to the tracing backend you wish to use. Supports Jaeger, Zipkin, and OTEL.
    //
    // Allowed values: `"jaeger"`, `"otel"`, `"zipkin"`
    withProvider(provider): { tracing+: { provider: provider } },
    withProviders(providers): { tracing+: { providers: providers } },
    // **Note:** This function merges passed data with existing values
    withProvidersMixin(providers): { tracing+: { providers+: providers } },
    // Specifies the service name to use on the tracer.
    withServiceName(serviceName): { tracing+: { service_name: serviceName } },
  },
  // Cipher Algorithm Configuration
  withCiphers(ciphers): { ciphers: ciphers },
  // Cipher Algorithm Configuration
  //
  // **Note:** This function merges passed data with existing values
  withCiphersMixin(ciphers): { ciphers+: ciphers },
  // Global outgoing network settings: Configure how outgoing network calls behave.
  withClients(clients): { clients: clients },
  // Global outgoing network settings: Configure how outgoing network calls behave.
  //
  // **Note:** This function merges passed data with existing values
  withClientsMixin(clients): { clients+: clients },
  // This is a CLI flag and environment variable and can not be set using the config file.
  withConfig(config): { config: if std.isArray(v=config) then config else [config] },
  // This is a CLI flag and environment variable and can not be set using the config file.
  //
  // **Note:** This function appends passed data to existing values
  withConfigMixin(config): { config+: if std.isArray(v=config) then config else [config] },
  // HTTP Cookie Configuration: Configure the HTTP Cookies. Applies to both CSRF and session cookies.
  withCookies(cookies): { cookies: cookies },
  // HTTP Cookie Configuration: Configure the HTTP Cookies. Applies to both CSRF and session cookies.
  //
  // **Note:** This function merges passed data with existing values
  withCookiesMixin(cookies): { cookies+: cookies },
  // Courier configuration: The courier is responsible for sending and delivering messages over email, sms, and other means.
  withCourier(courier): { courier: courier },
  // Courier configuration: The courier is responsible for sending and delivering messages over email, sms, and other means.
  //
  // **Note:** This function merges passed data with existing values
  withCourierMixin(courier): { courier+: courier },
  // Database related configuration: Miscellaneous settings used in database related tasks (cleanup, etc.)
  withDatabase(database): { database: database },
  // Database related configuration: Miscellaneous settings used in database related tasks (cleanup, etc.)
  //
  // **Note:** This function merges passed data with existing values
  withDatabaseMixin(database): { database+: database },
  withDev(dev): { dev: dev },
  // Data Source Name: DSN is used to specify the database credentials as a connection URI.
  withDsn(dsn): { dsn: dsn },
  // Enterprise features: Specifies enterprise features. Only effective in the Ory Network or with a valid license.
  withEnterprise(enterprise): { enterprise: enterprise },
  // Enterprise features: Specifies enterprise features. Only effective in the Ory Network or with a valid license.
  //
  // **Note:** This function merges passed data with existing values
  withEnterpriseMixin(enterprise): { enterprise+: enterprise },
  // Metrics port: The port the courier's metrics endpoint listens on (0/disabled by default). This is a CLI flag and environment variable and can not be set using the config file.
  //
  // Default: `0`
  withExposeMetricsPort(exposeMetricsPort): { 'expose-metrics-port': exposeMetricsPort },
  // Feature flags
  withFeatureFlags(featureFlags): { feature_flags: featureFlags },
  // Feature flags
  //
  // **Note:** This function merges passed data with existing values
  withFeatureFlagsMixin(featureFlags): { feature_flags+: featureFlags },
  // Hashing Algorithm Configuration
  withHashers(hashers): { hashers: hashers },
  // Hashing Algorithm Configuration
  //
  // **Note:** This function merges passed data with existing values
  withHashersMixin(hashers): { hashers+: hashers },
  withHelp(help): { help: help },
  withIdentity(identity): { identity: identity },
  // **Note:** This function merges passed data with existing values
  withIdentityMixin(identity): { identity+: identity },
  // Configure logging using the following options. Logging will always be sent to stdout and stderr.
  withLog(log): { log: log },
  // Configure logging using the following options. Logging will always be sent to stdout and stderr.
  //
  // **Note:** This function merges passed data with existing values
  withLogMixin(log): { log+: log },
  // OAuth2 Provider Configuration
  withOauth2Provider(oauth2Provider): { oauth2_provider: oauth2Provider },
  // OAuth2 Provider Configuration
  //
  // **Note:** This function merges passed data with existing values
  withOauth2ProviderMixin(oauth2Provider): { oauth2_provider+: oauth2Provider },
  // Organizations: Please use selfservice.methods.b2b instead. This key will be removed. Only effective in the Ory Network.
  //
  // Default: `[]`
  withOrganizations(organizations): { organizations: if std.isArray(v=organizations) then organizations else [organizations] },
  // Organizations: Please use selfservice.methods.b2b instead. This key will be removed. Only effective in the Ory Network.
  //
  // Default: `[]`
  //
  // **Note:** This function appends passed data to existing values
  withOrganizationsMixin(organizations): { organizations+: if std.isArray(v=organizations) then organizations else [organizations] },
  // Configure Preview Features
  withPreview(preview): { preview: preview },
  // Configure Preview Features
  //
  // **Note:** This function merges passed data with existing values
  withPreviewMixin(preview): { preview+: preview },
  // Config revision: Set a recognizable revision. This could be the commit time or a random value. This value is exposed at the `/health/config` endpoint and allows you to ensure that the correct config is loaded.
  withRevision(revision): { revision: revision },
  withSecrets(secrets): { secrets: secrets },
  // **Note:** This function merges passed data with existing values
  withSecretsMixin(secrets): { secrets+: secrets },
  withSecurity(security): { security: security },
  // **Note:** This function merges passed data with existing values
  withSecurityMixin(security): { security+: security },
  withSelfservice(selfservice): { selfservice: selfservice },
  // **Note:** This function merges passed data with existing values
  withSelfserviceMixin(selfservice): { selfservice+: selfservice },
  withServe(serve): { serve: serve },
  // **Note:** This function merges passed data with existing values
  withServeMixin(serve): { serve+: serve },
  withSession(session): { session: session },
  // **Note:** This function merges passed data with existing values
  withSessionMixin(session): { session+: session },
  // This is a CLI flag and environment variable and can not be set using the config file.
  //
  // Default: `false`
  withSqaOptOut(sqaOptOut): { 'sqa-opt-out': sqaOptOut },
  // Configure distributed tracing using OpenTelemetry
  withTracing(tracing): { tracing: tracing },
  // Configure distributed tracing using OpenTelemetry
  //
  // **Note:** This function merges passed data with existing values
  withTracingMixin(tracing): { tracing+: tracing },
  // The kratos version this config is written for.: SemVer according to https://semver.org/ prefixed with `v` as in our releases.
  withVersion(version): { version: version },
  // This is a CLI flag and environment variable and can not be set using the config file.
  //
  // Default: `false`
  withWatchCourier(watchCourier): { 'watch-courier': watchCourier },
}
