//
//  ProfileView.swift
//  cycle
//
//  Created by Cycle App Team on 26/9/25.
//

import SwiftUI
import Foundation
import UIKit // Required for iOS-specific colors and keyboard types

struct ProfileView: View {
    @EnvironmentObject private var rentalManager: RentalManager
    @State private var showingLogOutConfirmation = false
    @State private var showingAccountSettings = false
    @State private var showingHelpSupport = false
    @State private var showingPrivacyPolicy = false
    @State private var showingTermsOfService = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // User Profile Header
                    ProfileHeaderView(user: rentalManager.currentUser)
                    
                    // Account Management Section
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Account")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ProfileOptionRow(
                                iconName: "person.circle.fill", 
                                title: "Account Settings",
                                onTap: { showingAccountSettings = true }
                            )
                            
                            if rentalManager.getActiveRental() != nil {
                                ProfileOptionRow(
                                    iconName: "clock.fill", 
                                    title: "Current Rental",
                                    onTap: { navigateToActiveRental() }
                                )
                            }
                            
                            ProfileOptionRow(
                                iconName: "creditcard.fill", 
                                title: "Payment Methods",
                                onTap: { showPaymentMethods() }
                            )
                        }
                    }
                    
                    // Help & Support Section
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Help & Support")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ProfileOptionRow(
                                iconName: "questionmark.circle.fill", 
                                title: "Help Center",
                                onTap: { showingHelpSupport = true }
                            )
                            
                            ProfileOptionRow(
                                iconName: "shield.fill", 
                                title: "Privacy Policy",
                                onTap: { showingPrivacyPolicy = true }
                            )
                            
                            ProfileOptionRow(
                                iconName: "doc.text.fill", 
                                title: "Terms of Service",
                                onTap: { showingTermsOfService = true }
                            )
                        }
                    }
                    
                    // Logout Button
                    Button(action: {
                        showingLogOutConfirmation = true
                    }) {
                        HStack {
                            Image(systemName: "arrow.left.square.fill")
                                .foregroundColor(.red)
                            Text("Log Out")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Version Info
                    VStack(alignment: .center) {
                        Text("CycleRent v1.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("Made for VIT Campus")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical)
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showingLogOutConfirmation) {
                LogOutConfirmationView(onConfirm: { logoutUser() }, onCancel: { showingLogOutConfirmation = false })
            }
            .sheet(isPresented: $showingAccountSettings) {
                AccountSettingsView()
            }
            .sheet(isPresented: $showingHelpSupport) {
                HelpSupportView()
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PolicyView(title: "Privacy Policy", content: privacyPolicyContent)
            }
            .sheet(isPresented: $showingTermsOfService) {
                PolicyView(title: "Terms of Service", content: termsOfServiceContent)
            }
        }
    }
    
    private func logoutUser() {
        // In a real app, this would handle actual logout logic
        // For now, we'll just reset the user state
        rentalManager.logoutUser()
        showingLogOutConfirmation = false
    }
    
    private func navigateToActiveRental() {
        // In a real app, this would programmatically navigate to the My Rentals tab
        // and focus on the active rental details
        if let activeRental = rentalManager.getActiveRental() {
            // For now, we'll simulate this by printing and showing an alert
            print("Navigate to active rental: \(activeRental.id)")
            // In a complete implementation, we would use NavigationStack or tab selection
        }
    }
    
    private func showPaymentMethods() {
        // In a real app, this would show payment methods
        print("Show payment methods")
    }
    
    private var privacyPolicyContent: String {
        return """
CycleRent Privacy Policy

Last Updated: September 26, 2025

1. Introduction
Welcome to CycleRent. We respect your privacy and are committed to protecting your personal information.

2. Information We Collect
- User account information
- Rental history
- Location data (for bike tracking)

3. How We Use Your Information
- To provide and improve our services
- To process rentals and payments
- To communicate with you

4. Data Security
We implement appropriate security measures to protect your personal information.

5. Your Rights
You have the right to access, correct, or delete your personal information.

For more details, please contact our support team.
"""
    }
    
    private var termsOfServiceContent: String {
        return """
CycleRent Terms of Service

Last Updated: September 26, 2025

1. Introduction
By using CycleRent, you agree to these terms and conditions.

2. Rental Agreement
- You must be at least 18 years old to use our services
- You are responsible for the bike during the rental period
- Rentals are charged by the hour with a minimum of 1 hour

3. User Conduct
- Treat our bikes with care
- Return bikes to designated stations
- Report any damage immediately

4. Liability
CycleRent is not liable for any accidents or injuries that occur during bike use.

5. Termination
We may terminate your account for violation of these terms.

For more details, please contact our support team.
"""
    }
}

// Profile Header View
struct ProfileHeaderView: View {
    var user: User?
    
    var body: some View {
        HStack(spacing: 16) {
            // User Avatar
            VStack {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                    
                // User Badge (for premium users)
                if user?.isPremium ?? false {
                    Image(systemName: "crown.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.yellow)
                        .offset(x: 20, y: -20)
                }
            }
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user?.name ?? "Guest User")
                    .font(.title)
                    .fontWeight(.bold)
                    
                Text(user?.email ?? "user@example.com")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    
                HStack(spacing: 12) {
                    VStack {
                        Text("\(user?.rentalHistory.count ?? 0)")
                            .font(.headline)
                            .fontWeight(.bold)
                        Text("Rentals")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack {
                        Text(user?.isPremium ?? false ? "Premium" : "Standard")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(user?.isPremium ?? false ? .yellow : .blue)
                        Text("Member")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(
            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                           startPoint: .leading,
                           endPoint: .trailing)
        )
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

// Profile Option Row Component
struct ProfileOptionRow: View {
    var iconName: String
    var title: String
    var onTap: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: iconName)
                .foregroundColor(.blue)
                .frame(width: 24)
            Text(title)
                .font(.headline)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        .onTapGesture(perform: onTap)
        .padding(.horizontal)
    }
}

// Log Out Confirmation View
struct LogOutConfirmationView: View {
    var onConfirm: () -> Void
    var onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Log Out")
                .font(.title)
                .fontWeight(.bold)
                
            Text("Are you sure you want to log out?")
                .font(.headline)
                .multilineTextAlignment(.center)
                
            HStack(spacing: 16) {
                Button("Cancel") {
                    onCancel()
                }
                .foregroundColor(.blue)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.systemGray5))
                .cornerRadius(12)
                
                Button("Confirm") {
                    onConfirm()
                }
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.red)
                .cornerRadius(12)
            }
        }
        .padding(40)
        .frame(maxWidth: 350)
    }
}

// Account Settings View
struct AccountSettingsView: View {
    @EnvironmentObject private var rentalManager: RentalManager
    @State private var name = ""
    @State private var email = ""
    @State private var phoneNumber = ""
    @State private var showingSaveSuccess = false
    
    var body: some View {
        VStack {
            HStack {
                Text("Account Settings")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    // Close sheet
                }
                .foregroundColor(.blue)
            }
            .padding()
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // User Info Form
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Personal Information")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        FormTextField(
                            label: "Full Name",
                            placeholder: "Enter your name",
                            value: $name
                        )
                        
                        FormTextField(
                            label: "Email Address",
                            placeholder: "Enter your email",
                            value: $email,
                            isEmail: true
                        )
                        
                        FormTextField(
                            label: "Phone Number",
                            placeholder: "Enter your phone",
                            value: $phoneNumber
                        )
                    }
                    .padding(.horizontal)
                }
            }
            
            // Bottom Action Button
            VStack {
                Button("Save Changes") {
                    // Save changes to user profile
                    saveUserChanges()
                    showingSaveSuccess = true
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(15)
                .padding()
            }
            .sheet(isPresented: $showingSaveSuccess) {
                SuccessMessageView(message: "Profile updated successfully!")
            }
        }
        .edgesIgnoringSafeArea(.bottom)
        .onAppear {
            // Load existing user data
            loadUserData()
        }
    }
    
    private func loadUserData() {
        if let user = rentalManager.currentUser {
            name = user.name
            email = user.email
            phoneNumber = user.phoneNumber ?? ""
        }
    }
    
    private func saveUserChanges() {
        // In a real app, this would update the user data on a server
        // For now, we'll just update the local user object
        if var user = rentalManager.currentUser {
            user.name = name
            user.email = email
            user.phoneNumber = phoneNumber
            rentalManager.updateUser(user)
        }
    }
}

// Form Text Field Component
struct FormTextField: View {
    var label: String
    var placeholder: String
    @Binding var value: String
    var isEmail: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.headline)
                .foregroundColor(.secondary)
            
            TextField(placeholder, text: $value)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .keyboardType(isEmail ? .emailAddress : .default)
                .autocapitalization(isEmail ? .none : .words)
                .disableAutocorrection(isEmail)
        }
    }
}

// Help & Support View
struct HelpSupportView: View {
    var body: some View {
        VStack {
            HStack {
                Text("Help & Support")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    // Close sheet
                }
                .foregroundColor(.blue)
            }
            .padding()
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // FAQ Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Frequently Asked Questions")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HelpItem(
                            question: "How do I rent a bike?",
                            answer: "Simply select a bike from the Home screen and tap 'Book Now'. Make sure you have an active account and valid payment method."
                        )
                        
                        HelpItem(
                            question: "Where can I return the bike?",
                            answer: "You can return the bike to any designated CycleRent station on campus."
                        )
                        
                        HelpItem(
                            question: "How much does it cost?",
                            answer: "Rental rates vary by bike type, but typically start at ₹10 per hour with a minimum charge of 1 hour."
                        )
                    }
                    .padding(.horizontal)
                    
                    // Contact Support
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Contact Support")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        ContactSupportButton()
                    }
                    .padding(.horizontal)
                }
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

// Help Item Component
struct HelpItem: View {
    var question: String
    var answer: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(question)
                    .font(.headline)
                Spacer()
                Button(action: {
                    isExpanded.toggle()
                }) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .foregroundColor(.blue)
                }
            }
            
            if isExpanded {
                Text(answer)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// Contact Support Button
struct ContactSupportButton: View {
    var body: some View {
        Button(action: {
            // In a real app, this would open the email client
            print("Contact support")
        }) {
            HStack {
                Image(systemName: "envelope.fill")
                    .foregroundColor(.blue)
                Text("Email Support")
                    .foregroundColor(.blue)
                    .fontWeight(.semibold)
                Spacer()
                Text("support@cyclerent.example")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

// Policy View (for Privacy Policy and Terms of Service)
struct PolicyView: View {
    var title: String
    var content: String
    
    var body: some View {
        VStack {
            HStack {
                Text(title)
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    // Close sheet
                }
                .foregroundColor(.blue)
            }
            .padding()
            
            Divider()
            
            ScrollView {
                Text(content)
                    .font(.body)
                    .padding()
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

// Success Message View
struct SuccessMessageView: View {
    var message: String
    @State private var show = true
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.green)
            
            Text(message)
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Button("OK") {
                // Close sheet
            }
            .foregroundColor(.white)
            .frame(maxWidth: 200)
            .padding()
            .background(Color.blue)
            .cornerRadius(15)
        }
        .padding(40)
        .frame(maxWidth: 400)
    }
}

// Preview Provider
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(RentalManager())
    }
}