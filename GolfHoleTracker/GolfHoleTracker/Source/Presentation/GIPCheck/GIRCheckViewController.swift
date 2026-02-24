//
//  ViewController.swift
//  GolfHoleTracker
//
//  Created by evgeniyf on 24.02.2026.
//

import UIKit
import SwiftUI
import Combine
internal import _LocationEssentials

private enum Constants {
    static let title = "GIR Checker"
    static let emptyLabelTitle = "No data"
    static let shotLabel = " shot"
    static let animationDuration = 0.3
    
    enum TextFormats {
        static let parFormat = "Par: %d"
        static let girFormat = "GIR: %@"
        static let coordFormat = "(lat: %.6f, lon: %.6f)"
    }
}

final class GIRCheckViewController: UIViewController {
    
    // MARK: - Outlets
    
    @IBOutlet private weak var parLabel: UILabel!
    @IBOutlet private weak var girResultLabel: UILabel!
    @IBOutlet private weak var checkButton: UIButton!
    @IBOutlet private weak var tableView: UITableView! {
        didSet {
            tableView.backgroundView = emptyLabel
        }
    }
    
    @IBOutlet private weak var resultNilHeightConstraint: NSLayoutConstraint!
    
    private var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = Constants.emptyLabelTitle
        label.textColor = .lightGray
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Private properties
    
    private var viewModel = GIRCheckViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        bind()
    }
}

// MARK: - Private methods

extension GIRCheckViewController {
    
    private func setupUI() {
        title = Constants.title
        parLabel.text = String(format: Constants.TextFormats.parFormat, viewModel.parNumber)
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add,
                                                            target: self,
                                                            action: #selector(addShot))
    }

    private func bind() {
        viewModel.isButtonEnabled.assign(to: \.isEnabled, on: checkButton)
                                 .store(in: &cancellables)
        
        viewModel.$shots.receive(on: DispatchQueue.main)
                        .sink { [weak self] _ in self?.tableView.reloadData() }
                        .store(in: &cancellables)
        
        viewModel.$girResult.receive(on: DispatchQueue.main)
                            .dropFirst()
                            .sink { [weak self] in
                                self?.girResultLabel.text = String(format: Constants.TextFormats.girFormat, String($0))
                                self?.girResultLabel.textColor = $0 ? .green : .red
                                self?.showResultLabel()
                            }
                            .store(in: &cancellables)
        
        checkButton.addAction(UIAction { [weak self] _ in
            self?.viewModel.calculateGIR()
        }, for: .touchUpInside)
    }
    
    private func showResultLabel() {
        resultNilHeightConstraint?.isActive = false
        UIView.animate(withDuration: Constants.animationDuration) {
            self.view.layoutIfNeeded()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension GIRCheckViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        emptyLabel.isHidden = !viewModel.shots.isEmpty
        return viewModel.shots.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let shot = viewModel.shots[indexPath.row]
        
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "Cell")
        cell.textLabel?.text = (indexPath.row + 1).description + Constants.shotLabel
        cell.detailTextLabel?.text = String(format: Constants.TextFormats.coordFormat, shot.coordinate.latitude, shot.coordinate.longitude)
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            viewModel.removeShow(index: indexPath.row)
        }
    }
}

// MARK: - Actions

extension GIRCheckViewController {
    
    @objc private func addShot() {
        let addShowView = AddShotView { [weak viewModel] in
            viewModel?.addNewShot($0)
        }
        
        let hostingController = UIHostingController(rootView: addShowView)
        hostingController.modalPresentationStyle = .automatic
        present(hostingController, animated: true)
    }
}
