//
//  LoginViewController.swift
//  pearlbaku
//
//  Created by salchug on 10.12.25.
//

import UIKit
import FirebaseAuth
import FirebaseDatabase
import GoogleSignIn
import FirebaseCore

class LoginViewController: UIViewController {
    
    let applogo = UIImageView(image: UIImage(named: "neurosparkpng"))
    let welcomeText = UILabel()
    let descripText = UILabel()
    let emailField = UITextField()
    let emailText = UILabel()
    let passwordField = UITextField()
    let passwordText = UILabel()
    let forgotpswd = UILabel()
    let continueButton = UIButton()
    let leftLine = UIView()
    let orText = UILabel()
    let rightLine = UIView()
    let altButton = UIButton()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(hex: "#F7F6FA")
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        
        let backButton = UIBarButtonItem(image: UIImage(systemName: "arrow.left"),
                                         style: .plain,
                                         target: self,
                                         action: #selector(backAction))
        navigationItem.leftBarButtonItem = backButton
        
        configureUI()
        emailField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        passwordField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        updateFilledState()

    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func backAction() {
        navigationController?.popViewController(animated: true)
    }
    
    func configureUI() {
        configureAppLogo()
        configureWelcomeText()
        configureDescripText()
        configureEmailField()
        configureEmailText()
        configurePasswordField()
        configurePasswordText()
        configureForgotPassword()
        configureContinueButton()
        configureOrText()
        configureLeftLine()
        configureRightLine()
        configureAltButton()
    }
    
    func configureAppLogo() {
        applogo.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(applogo)
        NSLayoutConstraint.activate([
            applogo.topAnchor.constraint(equalTo: view.topAnchor, constant: 112),
            applogo.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 144),
            applogo.widthAnchor.constraint(equalToConstant: 101),
            applogo.heightAnchor.constraint(equalToConstant: 114)
        ])
    }
    
    func configureWelcomeText() {
        welcomeText.text = "Welcome!"
        welcomeText.textAlignment = .center
        welcomeText.textColor = UIColor(hex: "#252525")
        welcomeText.font = UIFont.boldSystemFont(ofSize: 38)
        welcomeText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(welcomeText)
        NSLayoutConstraint.activate([
            welcomeText.topAnchor.constraint(equalTo: view.topAnchor, constant: 125),
            welcomeText.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }
    
    func configureDescripText() {
        descripText.text = "Sign in or create a new account to begin."
        descripText.textAlignment = .center
        descripText.numberOfLines = 3
        descripText.textColor = UIColor(hex: "#252525")
        descripText.font = UIFont.systemFont(ofSize: 15)
        descripText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(descripText)
        NSLayoutConstraint.activate([
            descripText.topAnchor.constraint(equalTo: view.topAnchor, constant: 185),
            descripText.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            descripText.widthAnchor.constraint(equalToConstant: 344)
        ])
    }
    
    func configureEmailText() {
        emailText.text = "Your Email"
        emailText.textColor = UIColor(hex: "#292929")
        emailText.font = UIFont.boldSystemFont(ofSize: 10)
        emailText.textAlignment = .left
        emailText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(emailText)
        NSLayoutConstraint.activate([
            emailText.bottomAnchor.constraint(equalTo: emailField.topAnchor, constant: -6),
            emailText.leftAnchor.constraint(equalTo: emailField.leftAnchor, constant: 4)
        ])
    }
    
    func configureEmailField() {
        emailField.placeholder = "Enter your email address"
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none
        emailField.autocorrectionType = .no
        emailField.textColor = .black
        emailField.layer.borderWidth = 1
        emailField.layer.cornerRadius = 8
        emailField.layer.borderColor = UIColor(hex: "#8D8D8D").cgColor
        emailField.setPadding(left: 40)
        emailField.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImageView = UIImageView(image: UIImage(systemName: "envelope"))
        iconImageView.tintColor = .gray
        iconImageView.frame = CGRect(x: 0, y: 0, width: 25, height: 15)
        iconImageView.contentMode = .scaleAspectFit
        
        let iconContainerView = UIView(frame: CGRect(x: 0, y: 0, width: 45, height: 35))
        iconContainerView.addSubview(iconImageView)
        iconImageView.center = iconContainerView.center
        emailField.leftView = iconContainerView
        emailField.leftViewMode = .always
        
        view.addSubview(emailField)
        NSLayoutConstraint.activate([
            emailField.topAnchor.constraint(equalTo: view.topAnchor, constant: 291),
            emailField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emailField.widthAnchor.constraint(equalToConstant: 345),
            emailField.heightAnchor.constraint(equalToConstant: 37)
        ])
    }
    
    func configurePasswordText() {
        passwordText.text = "Your Password"
        passwordText.textColor = UIColor(hex: "#292929")
        passwordText.font = UIFont.boldSystemFont(ofSize: 10)
        passwordText.textAlignment = .left
        passwordText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(passwordText)
        NSLayoutConstraint.activate([
            passwordText.bottomAnchor.constraint(equalTo: passwordField.topAnchor, constant: -6),
            passwordText.leftAnchor.constraint(equalTo: passwordField.leftAnchor, constant: 4)
        ])
    }
    
    func configurePasswordField() {
        passwordField.placeholder = "Enter your password"
        passwordField.layer.borderWidth = 1
        passwordField.layer.cornerRadius = 8
        passwordField.textColor = .black
        passwordField.layer.borderColor = UIColor(hex: "#8D8D8D").cgColor
        passwordField.setPadding(left: 40)
        passwordField.isSecureTextEntry = true
        passwordField.translatesAutoresizingMaskIntoConstraints = false
        
        let lockImageView = UIImageView(image: UIImage(systemName: "lock"))
        lockImageView.tintColor = .gray
        lockImageView.frame = CGRect(x: 0, y: 0, width: 30, height: 20)
        lockImageView.contentMode = .scaleAspectFit
        
        let lockContainerView = UIView(frame: CGRect(x: 0, y: 0, width: 45, height: 35))
        lockContainerView.addSubview(lockImageView)
        lockImageView.center = lockContainerView.center
        passwordField.leftView = lockContainerView
        passwordField.leftViewMode = .always
        
        let eyeButton = UIButton(type: .system)
        eyeButton.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        eyeButton.tintColor = .gray
        eyeButton.frame = CGRect(x: 0, y: 0, width: 25, height: 20)
        eyeButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        
        let eyeContainerView = UIView(frame: CGRect(x: 0, y: 0, width: 45, height: 35))
        eyeContainerView.addSubview(eyeButton)
        eyeButton.center = eyeContainerView.center
        passwordField.rightView = eyeContainerView
        passwordField.rightViewMode = .always
        
        view.addSubview(passwordField)
        NSLayoutConstraint.activate([
            passwordField.topAnchor.constraint(equalTo: view.topAnchor, constant: 368),
            passwordField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            passwordField.widthAnchor.constraint(equalToConstant: 345),
            passwordField.heightAnchor.constraint(equalToConstant: 37)
        ])
    }
    
    @objc func togglePasswordVisibility() {
        passwordField.isSecureTextEntry.toggle()
        
        if let eyeButton = passwordField.rightView?.subviews.first as? UIButton {
            let iconName = passwordField.isSecureTextEntry ? "eye.slash" : "eye"
            eyeButton.setImage(UIImage(systemName: iconName), for: .normal)
        }
        
    }
    
    func configureForgotPassword() {
        forgotpswd.text = "Forgot Password?"
        forgotpswd.font = UIFont.systemFont(ofSize: 10)
        forgotpswd.attributedText = NSAttributedString(
            string: forgotpswd.text ?? "",
            attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue]
        )
        forgotpswd.textColor = UIColor(hex: "#E7AE21")
        forgotpswd.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(forgotpswd)
        NSLayoutConstraint.activate([
            forgotpswd.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 6),
            forgotpswd.rightAnchor.constraint(equalTo: passwordField.rightAnchor, constant: 4)
        ])
    }
    
    func configureContinueButton() {
        continueButton.setTitle("Continue", for: .normal)
        continueButton.backgroundColor = UIColor(hex: "#DEBF6D")
        continueButton.layer.cornerRadius = 8
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(continueButton)
        NSLayoutConstraint.activate([
            continueButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 486),
            continueButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            continueButton.widthAnchor.constraint(equalToConstant: 344),
            continueButton.heightAnchor.constraint(equalToConstant: 45)
        ])
        
        continueButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
    }
    
    @objc func handleLogin() {
        
        UIView.animate(withDuration: 0.1,
                       animations: {
                           self.continueButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                       },
                       completion: { _ in
                           UIView.animate(withDuration: 0.1) {
                               self.continueButton.transform = CGAffineTransform.identity
                           }
                       })
        
        guard let email = emailField.text,
              let password = passwordField.text,
              !email.isEmpty,
              !password.isEmpty else {
            showAlert(message: "Please fill in all fields.")
            return
        }
        
        // Show loading indicator
        let loadingIndicator = UIActivityIndicatorView(style: .medium)
        loadingIndicator.center = continueButton.center
        loadingIndicator.startAnimating()
        view.addSubview(loadingIndicator)
        continueButton.isEnabled = false
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            // Remove loading indicator
            loadingIndicator.removeFromSuperview()
            self.continueButton.isEnabled = true
            
            if let error = error {
                let message: String
                if error.localizedDescription.contains("password") {
                    message = "Wrong password."
                } else if error.localizedDescription.contains("user") || error.localizedDescription.contains("account") {
                    message = "Invalid email or account does not exist."
                } else if error.localizedDescription.contains("network") {
                    message = "Network error. Please check your internet connection."
                } else {
                    message = "Login failed. Please try again."
                }
                self.showAlert(message: message)
                return
            }
            
            guard let uid = result?.user.uid else {
                self.showAlert(message: "Failed to get user ID.")
                return
            }
            
            let database = Database.database(
                url: "https://pearlbaku-21200-default-rtdb.europe-west1.firebasedatabase.app/"
            ).reference()
            
            database.child("users").child(uid).getData { error, snapshot in
                if let error = error {
                    self.showAlert(message: "Database error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = snapshot?.value as? [String: Any] else {
                    self.showAlert(message: "User data not found.")
                    return
                }
                
                // Success! Switch to main tab bar
                AppRouter.shared.switchToMainTabBar()
                
                UserSession.shared.userName = data["name"] as? String ?? "User"
                UserSession.shared.userEmail = data["email"] as? String ?? email

                AppRouter.shared.switchToMainTabBar()
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private var handle: AuthStateDidChangeListenerHandle?


    
    func updateFilledState() {
        let isEmailFilled = !(emailField.text?.isEmpty ?? true)
        let isPasswordFilled = !(passwordField.text?.isEmpty ?? true)

        if isEmailFilled && isPasswordFilled {
            continueButton.backgroundColor = UIColor(hex: "#E7AE21")
            continueButton.isEnabled = true
        } else {
            continueButton.backgroundColor = UIColor(hex: "#DEBF6D")
            continueButton.isEnabled = false
        }
        
        if isEmailFilled {
            emailField.layer.borderColor = UIColor(hex: "#E7AE21").cgColor
        } else {
            emailField.layer.borderColor = UIColor(hex: "#8D8D8D").cgColor
        }
        
        if isPasswordFilled {
            passwordField.layer.borderColor = UIColor(hex: "#E7AE21").cgColor
        } else {
            passwordField.layer.borderColor = UIColor(hex: "#8D8D8D").cgColor

        }
    }

    @objc func textFieldDidChange() {
        updateFilledState()
    }

    
    
    private func configureOrText() {
        orText.text = "Or"
        orText.textColor = UIColor(hex: "#5E5E5E")
        orText.font = UIFont.systemFont(ofSize: 9)
        orText.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(orText)
        NSLayoutConstraint.activate([
            orText.topAnchor.constraint(equalTo: view.topAnchor, constant: 557),
            orText.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func configureLeftLine() {
        leftLine.backgroundColor = UIColor(hex: "#B6B6B6")
        leftLine.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(leftLine)
        NSLayoutConstraint.activate([
            leftLine.topAnchor.constraint(equalTo: view.topAnchor, constant: 562),
            leftLine.leadingAnchor.constraint(equalTo: orText.leadingAnchor, constant: 8),
            leftLine.widthAnchor.constraint(equalToConstant: 72),
            leftLine.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    private func configureRightLine() {
        rightLine.backgroundColor = UIColor(hex: "#B6B6B6")
        rightLine.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rightLine)
        NSLayoutConstraint.activate([
            rightLine.topAnchor.constraint(equalTo: view.topAnchor, constant: 562),
            rightLine.trailingAnchor.constraint(equalTo: orText.trailingAnchor, constant: -8),
            rightLine.widthAnchor.constraint(equalToConstant: 72),
            rightLine.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    
    func configureAltButton() {
        altButton.setImage(UIImage(named: "googlebutton.png"), for: .normal)
        altButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(altButton)
        NSLayoutConstraint.activate([
            altButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 595),
            altButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            altButton.widthAnchor.constraint(equalToConstant: 345),
            altButton.heightAnchor.constraint(equalToConstant: 45)
        ])
        
        altButton.addTarget(self, action: #selector(altButtonTapped), for: .touchUpInside)
    }
    
    @objc private func altButtonTapped() {
        UIView.animate(withDuration: 0.1,
                       animations: {
                            self.altButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                       },
                       completion: { _ in
                           UIView.animate(withDuration: 0.1) {
                               self.altButton.transform = CGAffineTransform.identity
                           }
                       })
        
        // Start Google Sign-In flow
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.showAlert(message: "Google Sign-In failed: \(error.localizedDescription)")
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                self.showAlert(message: "Failed to get Google authentication token")
                return
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: user.accessToken.tokenString)
            
            // Sign in to Firebase with Google credential
            Auth.auth().signIn(with: credential) { [weak self] authResult, error in
                guard let self = self else { return }
                
                if let error = error {
                    self.showAlert(message: "Firebase authentication failed: \(error.localizedDescription)")
                    return
                }
                
                // Check if user exists in database, if not create new user
                guard let user = authResult?.user else {
                    self.showAlert(message: "Failed to get user information")
                    return
                }
                
                self.checkAndCreateUserInDatabase(user: user)
            }
        }
    }
    

    private func checkAndCreateUserInDatabase(user: User) {
        let database = Database.database(
            url: "https://pearlbaku-21200-default-rtdb.europe-west1.firebasedatabase.app/"
        ).reference()
        
        let userRef = database.child("users").child(user.uid)
        
        userRef.getData { [weak self] error, snapshot in
            guard let self = self else { return }
            
            if let error = error {
                self.showAlert(message: "Database error: \(error.localizedDescription)")
                return
            }
            
            // If user doesn't exist in database, create a new entry
            if snapshot?.exists() != true {
                let userData: [String: Any] = [
                    "email": user.email ?? "",
                    "name": user.displayName ?? "",
                    "createdAt": Date().timeIntervalSince1970,
                    "provider": "google"
                ]
                
                userRef.setValue(userData) { error, _ in
                    if let error = error {
                        self.showAlert(message: "Failed to save user data: \(error.localizedDescription)")
                        return
                    }
                    
                    // Navigate to home after creating user
                    self.navigateToHome(user: user)
                }
            } else {
                // User exists, navigate to home
                self.navigateToHome(user: user)
            }
        }
    }

    private func navigateToHome(user: User) {
        let database = Database.database(
            url: "https://pearlbaku-21200-default-rtdb.europe-west1.firebasedatabase.app/"
        ).reference()
        
        database.child("users").child(user.uid).getData { [weak self] error, snapshot in
            guard let self = self else { return }
            
            if let error = error {
                self.showAlert(message: error.localizedDescription)
                return
            }
            
            guard let data = snapshot?.value as? [String: Any] else {
                self.showAlert(message: "User data not found.")
                return
            }
            
            UserSession.shared.userName = data["name"] as? String ?? "User"
            UserSession.shared.userEmail = data["email"] as? String ?? user.email ?? ""
            
            AppRouter.shared.switchToMainTabBar()
        }
    }
    
}

