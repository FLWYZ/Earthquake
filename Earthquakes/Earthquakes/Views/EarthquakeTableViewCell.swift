//
//  EarthquakeTableViewCell.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import UIKit

final class EarthquakeTableViewCell: UITableViewCell {
    
    static let reuseIdentifier = "EarthquakeCell"
    
    private let magnitudeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.layer.cornerRadius = 30
        label.clipsToBounds = true
        return label
    }()
    
    private let placeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 2
        return label
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let depthLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13)
        label.textColor = .tertiaryLabel
        return label
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .leading
        return stack
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .systemBackground
        
        contentView.addSubview(magnitudeLabel)
        contentView.addSubview(stackView)
        
        stackView.addArrangedSubview(placeLabel)
        stackView.addArrangedSubview(timeLabel)
        stackView.addArrangedSubview(depthLabel)
        
        magnitudeLabel.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            magnitudeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            magnitudeLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            magnitudeLabel.widthAnchor.constraint(equalToConstant: 60),
            magnitudeLabel.heightAnchor.constraint(equalToConstant: 60),
            
            stackView.leadingAnchor.constraint(equalTo: magnitudeLabel.trailingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 12),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with earthquake: Earthquake) {
        placeLabel.text = earthquake.place
        timeLabel.text = earthquake.formattedTime
        depthLabel.text = "深度: \(earthquake.formattedDepth)"
        magnitudeLabel.text = earthquake.formattedMagnitude
        
        if earthquake.isMajor {
            magnitudeLabel.backgroundColor = .systemRed
            contentView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.05)
            contentView.layer.borderColor = UIColor.systemRed.withAlphaComponent(0.3).cgColor
            contentView.layer.borderWidth = 1
            contentView.layer.cornerRadius = 8
        } else {
            magnitudeLabel.backgroundColor = .systemOrange
            contentView.backgroundColor = .systemBackground
            contentView.layer.borderWidth = 0
            contentView.layer.cornerRadius = 0
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        magnitudeLabel.backgroundColor = .systemOrange
        contentView.backgroundColor = .systemBackground
        contentView.layer.borderWidth = 0
        contentView.layer.cornerRadius = 0
    }
}
