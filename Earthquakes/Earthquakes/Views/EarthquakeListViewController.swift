//
//  EarthquakeListViewController.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import UIKit
import Combine

@MainActor
final class EarthquakeListViewController: UIViewController {
    
    private let viewModel: EarthquakeListViewModel
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.delegate = self
        table.dataSource = self
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 90
        table.separatorStyle = .singleLine
        table.register(EarthquakeTableViewCell.self, forCellReuseIdentifier: EarthquakeTableViewCell.reuseIdentifier)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private lazy var errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("重新加载", for: .normal)
        button.addTarget(self, action: #selector(refreshData), for: .touchUpInside)
        button.isHidden = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    init(viewModel: EarthquakeListViewModel? = nil) {
        self.viewModel = viewModel ?? EarthquakeListViewModel()
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        Task {
            await viewModel.fetchEarthquakes()
        }
    }
    
    private func setupUI() {
        title = "地震列表"
        view.backgroundColor = .systemBackground
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        view.addSubview(errorLabel)
        view.addSubview(refreshButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            refreshButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            refreshButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16)
        ])
    }
    
    private func setupBindings() {
        Task {
            for await state in viewModel.$state.values {
                handleState(state)
            }
        }
    }
    
    private func handleState(_ state: EarthquakeListViewModel.State) {
        switch state {
        case .idle:
            break
        case .loading:
            activityIndicator.startAnimating()
            tableView.isHidden = true
            errorLabel.isHidden = true
            refreshButton.isHidden = true
        case .success:
            activityIndicator.stopAnimating()
            tableView.isHidden = false
            errorLabel.isHidden = true
            refreshButton.isHidden = true
            tableView.reloadData()
        case .failure(let errorMessage):
            activityIndicator.stopAnimating()
            tableView.isHidden = true
            errorLabel.text = errorMessage
            errorLabel.isHidden = false
            refreshButton.isHidden = false
        }
    }
    
    @objc private func refreshData() {
        Task {
            await viewModel.fetchEarthquakes()
        }
    }
    
    private func navigateToDetail(with earthquake: Earthquake) {
        let detailViewModel = EarthquakeDetailViewModel(earthquake: earthquake)
        let detailVC = EarthquakeDetailViewController(viewModel: detailViewModel)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

extension EarthquakeListViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.earthquakes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: EarthquakeTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? EarthquakeTableViewCell,
              let earthquake = viewModel.earthquake(at: indexPath.row) else {
            return UITableViewCell()
        }
        
        cell.configure(with: earthquake)
        return cell
    }
}

extension EarthquakeListViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let earthquake = viewModel.earthquake(at: indexPath.row) else { return }
        navigateToDetail(with: earthquake)
    }
}
