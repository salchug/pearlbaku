//
//  ViewController.swift
//  pearlbaku
//
//  Created by salchug on 05.12.25.
//

import UIKit

class GetStartedViewController: UIViewController {
    
    let childpng = UIImageView(image: UIImage(named: "child.png"))
    let welcomeText = UILabel()
    let descripText = UILabel()
    let createButton = UIButton()
    let loginButoon = UIButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        addLightBlur()
        configureUI()
    }
    
    private func setupBackground() {
        let backgroundImage = UIImageView(image: UIImage(named: "loginpagebgphoto.jpg"))
        backgroundImage.contentMode = .scaleAspectFill
        backgroundImage.clipsToBounds = true

        view.addSubview(backgroundImage)
        view.sendSubviewToBack(backgroundImage)

        backgroundImage.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundImage.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImage.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImage.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImage.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func addLightBlur() {
        let overlayView = UIView()
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        overlayView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(overlayView)

        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    
    func configureUI() {
       // configureChildPng()
        configureWelcomeText()
        configureDescripText()
        configureCreateButton()
        configureLoginButton()
    }

 /*   func configureChildPng() {
        childpng.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(childpng)
        
        NSLayoutConstraint.activate([
            childpng.topAnchor.constraint(equalTo: view.topAnchor, constant: 107),
            childpng.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            childpng.widthAnchor.constraint(equalToConstant: 344),
            childpng.heightAnchor.constraint(equalToConstant: 397)
        ])
    } */
    
    func configureWelcomeText() {
        welcomeText.text = "Welcome!"
        welcomeText.textAlignment = .center
        welcomeText.textColor = UIColor(hex: "#F7F6FA")
        welcomeText.font = UIFont.boldSystemFont(ofSize: 38)
        welcomeText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(welcomeText)
        NSLayoutConstraint.activate([
            welcomeText.topAnchor.constraint(equalTo: view.topAnchor, constant: 551),
            welcomeText.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }
    
    func configureDescripText() {
        descripText.text = "Sign in or create a new account to begin."
        descripText.textAlignment = .center
        descripText.numberOfLines = 3
        descripText.textColor = UIColor(hex: "#F7F6FA")
        descripText.font = UIFont.systemFont(ofSize: 15)
        descripText.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(descripText)
        NSLayoutConstraint.activate([
            descripText.topAnchor.constraint(equalTo: view.topAnchor, constant: 595),
            descripText.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            descripText.widthAnchor.constraint(equalToConstant: 344)
        ])
    }
    
    func configureCreateButton() {
        createButton.setTitle("Create Account", for: .normal)
        createButton.backgroundColor = UIColor(hex: "#E7AE21")
        createButton.layer.cornerRadius = 8
        createButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(createButton)
        NSLayoutConstraint.activate([
            createButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 662),
            createButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            createButton.widthAnchor.constraint(equalToConstant: 344),
            createButton.heightAnchor.constraint(equalToConstant: 45)
        ])
        
        createButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)
    }
    
    @objc func handleRegister() {
        
        UIView.animate(withDuration: 0.1,
                       animations: {
                            self.createButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                       },
                       completion: { _ in
                           UIView.animate(withDuration: 0.1) {
                               self.createButton.transform = CGAffineTransform.identity
                           }
                       })
        
        let createAccVC = CreateAccViewController()
        navigationController?.pushViewController(createAccVC, animated: true)
    }
    
    func configureLoginButton() {
        loginButoon.setTitle("Already have account? Log in", for: .normal)
        loginButoon.layer.borderWidth = 1
        loginButoon.layer.borderColor = UIColor(hex: "#E7AE21").cgColor
        loginButoon.layer.cornerRadius = 8
        loginButoon.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(loginButoon)
        NSLayoutConstraint.activate([
            loginButoon.topAnchor.constraint(equalTo: view.topAnchor, constant: 723),
            loginButoon.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loginButoon.widthAnchor.constraint(equalToConstant: 344),
            loginButoon.heightAnchor.constraint(equalToConstant: 45)
        ])
        
        loginButoon.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
    }
    
    @objc private func handleLogin() {
        
        UIView.animate(withDuration: 0.1,
                       animations: {
                            self.loginButoon.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                       },
                       completion: { _ in
                           UIView.animate(withDuration: 0.1) {
                               self.loginButoon.transform = CGAffineTransform.identity
                           }
                       })
        
        let loginVC = LoginViewController()
        navigationController?.pushViewController(loginVC, animated: true)
    }
    
}
