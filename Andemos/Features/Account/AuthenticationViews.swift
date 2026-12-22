//
//  AuthenticationViews.swift
//  Andemos
//
//  Milestone 1: the sign-in and create-account pages — Sign in with Apple
//  first, then email. Both are optional; Andemos works fully without an account.
//
//  An email account lives on this device until Andemos has a server: its password
//  hash is in the Keychain (`CredentialVault`), and the address is not yet
//  verified by mail.
//

import AuthenticationServices
import SwiftData
import SwiftUI

/// Which page the reader is on.
enum AuthenticationMode: String, Identifiable, Hashable {
    case signIn
    case createAccount

    var id: String { rawValue }
}

/// The sign-in and create-account pages, presented as a sheet.
struct AuthenticationSheet: View {
    let environment: AppEnvironment
    @State var mode: AuthenticationMode

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            AuthenticationForm(environment: environment, mode: $mode) { dismiss() }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

/// One page: Sign in with Apple, then the email form, then a link to the
/// other page. Used by the sheet and by onboarding.
struct AuthenticationForm: View {
    let environment: AppEnvironment
    @Binding var mode: AuthenticationMode
    /// Called once the reader is signed in.
    let onSignedIn: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmation = ""
    @State private var errorMessage: String?

    @FocusState private var focusedField: Field?

    private enum Field: Hashable { case name, email, password, confirmation }

    private var isCreating: Bool { mode == .createAccount }

    /// iOS recognizes a sign-up form — an email followed by two secure
    /// fields — and fills both with a strong password it generates, from a
    /// panel XCUITest can't drive. So UI tests type into plain fields; every
    /// other launch uses secure ones.
    private let usesPlainPasswordFields = CommandLine.arguments.contains("-AndemosUITesting")

    private var canSubmit: Bool {
        let hasEmail = !email.trimmingCharacters(in: .whitespaces).isEmpty
        if isCreating {
            return hasEmail && !name.trimmingCharacters(in: .whitespaces).isEmpty
                && !password.isEmpty && password == confirmation
        }
        return hasEmail && !password.isEmpty
    }

    var body: some View {
        AndemosForm {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(isCreating ? "Create your account" : "Welcome back")
                        .andemosDisplay()
                    Text(isCreating
                         ? "An account keeps your name with your rule of life. Prayer, the sacraments, and your parish never require one."
                         : "Sign in to the account on this device.")
                        .andemosSupporting()
                }
                .listRowBackground(Color.clear)
                // Standard leading inset: at zero, the row's rounded clip
                // cut the first letter of the title and the last line.
                .listRowInsets(.vertical, 0)
            }

            // Only when the app is signed by a team that has the capability;
            // without it the button can only fail.
            if AppCapabilities.signInWithApple {
                Section {
                    SignInWithAppleButton(isCreating ? .signUp : .signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        handleApple(result)
                    }
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(height: 50)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .accessibilityIdentifier("auth.apple")
                } footer: {
                    Text("Apple can hide your email from Andemos. Andemos never sees your Apple Account password.")
                }
            }

            Section {
                if isCreating {
                    TextField("Name", text: $name)
                        .accessibilityIdentifier("auth.name")
                        .textContentType(.name)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .email }
                }
                TextField("Email", text: $email)
                    .accessibilityIdentifier("auth.email")
                    // The username, so a password iOS saves — or suggests —
                    // is stored for this account and AutoFills at sign-in.
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .password }
                passwordField("Password", text: $password, contentType: isCreating ? .newPassword : .password)
                    .accessibilityIdentifier("auth.password")
                    .focused($focusedField, equals: .password)
                    .submitLabel(isCreating ? .next : .go)
                    .onSubmit {
                        if isCreating { focusedField = .confirmation } else { submit() }
                    }
                if isCreating {
                    passwordField("Confirm password", text: $confirmation, contentType: .newPassword)
                        .accessibilityIdentifier("auth.confirm")
                        .focused($focusedField, equals: .confirmation)
                        .submitLabel(.go)
                        .onSubmit(submit)
                }
            } header: {
                Text(isCreating ? "Or create an account with email" : "Or sign in with email")
            } footer: {
                if isCreating {
                    if !confirmation.isEmpty, password != confirmation {
                        Text("The passwords don’t match.")
                            .foregroundStyle(AndemosColors.danger)
                    } else {
                        Text("At least \(AccountValidation.minimumPasswordLength) characters, with a letter and a number. Kept on this device.")
                    }
                }
            }

            Section {
                Button(isCreating ? "Create account" : "Sign in", action: submit)
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .disabled(!canSubmit)
                    .accessibilityIdentifier("auth.submit")
            }

            Section {
                Button(isCreating ? "Already have an account? Sign in" : "New to Andemos? Create an account") {
                    errorMessage = nil
                    mode = isCreating ? .signIn : .createAccount
                }
                .frame(maxWidth: .infinity)
                .font(.andemos(.subheadline))
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .andemosScreenBackground()
        .navigationTitle(isCreating ? "Create account" : "Sign in")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "Couldn’t sign in",
            isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })
        ) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    @ViewBuilder
    private func passwordField(_ title: LocalizedStringResource, text: Binding<String>, contentType: UITextContentType) -> some View {
        if usesPlainPasswordFields {
            TextField(String(localized: title), text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        } else {
            SecureField(String(localized: title), text: text)
                .textContentType(contentType)
        }
    }

    private func submit() {
        guard canSubmit else { return }
        attempt {
            if isCreating {
                try environment.accountStore.signUp(name: name, email: email, password: password)
            } else {
                try environment.accountStore.signIn(email: email, password: password)
            }
        }
    }

    private func handleApple(_ result: Result<ASAuthorization, any Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                errorMessage = String(localized: "Sign in with Apple didn’t return an account. Please try again.")
                return
            }
            attempt {
                try environment.accountStore.signInWithApple(
                    userID: credential.user,
                    name: credential.fullName,
                    email: credential.email
                )
            }
        case .failure(let error):
            // Closing the Apple sheet is a choice, not an error.
            if (error as? ASAuthorizationError)?.code == .canceled { return }
            errorMessage = String(localized: "Sign in with Apple isn’t available right now. You can use email, or continue without an account.")
        }
    }

    private func attempt(_ operation: () throws -> Void) {
        do {
            try operation()
            password = ""
            confirmation = ""
            onSignedIn()
        } catch {
            errorMessage = AppEnvironment.message(for: error)
        }
    }
}

#Preview("Create account") {
    @Previewable @State var mode = AuthenticationMode.createAccount
    if let container = try? ModelContainer(for: Schema(AndemosSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)) {
        NavigationStack {
            AuthenticationForm(
                environment: AppEnvironment(context: container.mainContext, vault: InMemoryCredentialVault()),
                mode: $mode
            ) {}
        }
    }
}
