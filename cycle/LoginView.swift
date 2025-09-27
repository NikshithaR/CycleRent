//
//  LoginView.swift
//  cycle
//
//  Created by Cycle App Team on 26/9/25.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var rentalManager: RentalManager
    @State private var email = ""
    @State private var vitId = ""
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var isLoading = false

    var body: some View {
        VStack {
            Spacer()
            
            // Logo and Title
            VStack(spacing: 20) {
                Image(systemName: "bicycle")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.blue)
                
                Text("CycleRent")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Text("VIT Campus Bike Rental")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Login Form
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("VIT Student Email")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter your VIT student email", text: $email)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("VIT ID Card Number")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter your VIT ID (e.g., 23BCE2021)", text: $vitId)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.characters)
                }
                
                Button(action: { authenticateUser() }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .cornerRadius(12)
                    } else {
                        Text("Login as VIT Student")
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                }
                .disabled(isLoading || email.isEmpty || vitId.isEmpty)
                .padding(.top, 24)
            }
            
            Spacer()
            Spacer()
            
            // Disclaimer
            Text("This service is only available for VIT students.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
        .alert(isPresented: $showingError) {
            Alert(title: Text("Authentication Failed"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    private func authenticateUser() {
        isLoading = true
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            // Check if the current user exists, if not create a new one
            var user = rentalManager.currentUser ?? User(
                id: UUID(),
                name: "",
                email: email,
                phoneNumber: nil,
                activeRentalId: nil,
                rentalHistory: [],
                isPremium: false,
                vitId: vitId,
                isEmailVerified: false,
                isStudentValidated: false
            )
            
            // Update user information
            user.email = email
            user.vitId = vitId
            
            // Validate VIT email and ID
            if !user.isValidVitEmail() {
                showingError = true
                errorMessage = "Please enter a valid VIT student email (e.g., student@vitstudent.ac.in)"
                isLoading = false
                return
            }
            
            if !user.isValidVitId() {
                showingError = true
                errorMessage = "Please enter a valid VIT ID card number (e.g., 23BCE2021)"
                isLoading = false
                return
            }
            
            // In a real app, we would verify this information with a backend service
            // For now, we'll just mark the user as validated
            user.isStudentValidated = true
            user.isEmailVerified = true
            
            // Set the user's name based on the email (e.g., barath.s2023@vitstudent.ac.in -> Barath S)
            if let namePart = email.split(separator: "@").first?
                                .replacingOccurrences(of: ".", with: " ") {
                user.name = namePart.capitalized
            }
            
            // Update the user in the rental manager
            rentalManager.updateUser(user)
            
            isLoading = false
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(RentalManager())
    }
}