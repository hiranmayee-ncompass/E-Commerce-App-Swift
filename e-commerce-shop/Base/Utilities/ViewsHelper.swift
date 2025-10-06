//
//  ViewsHelper.swift
//  e-commerce-shop
//
//  Created by Hiranmayee Mishra on 27/01/25.
//

import Foundation
import UIKit

extension ViewController {
    
    static func createSegmentedControl() -> UISegmentedControl {
        let control = UISegmentedControl(items: ["All", "Clothing", "Jewellery", "Electronics"])
        control.selectedSegmentIndex = 0
        control.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        control.selectedSegmentTintColor = UIColor.systemBlue
        control.setTitleTextAttributes([.foregroundColor: UIColor.systemBlue, .font: UIFont.boldSystemFont(ofSize: 14)], for: .normal)
        control.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.boldSystemFont(ofSize: 14)], for: .selected)
        control.layer.cornerRadius = 10
        control.layer.masksToBounds = true
        control.layer.borderWidth = 1
        control.layer.borderColor = UIColor.systemBlue.cgColor
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
        
    }
    
    static func createFloatingButton() -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("Filter By", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor.systemBlue
        button.layer.cornerRadius = 25
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    static func createDropdownMenu() -> UIView {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 10
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 5)
        view.layer.shadowRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }
    
    static func createDropdownButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        button.contentHorizontalAlignment = .left
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
}
