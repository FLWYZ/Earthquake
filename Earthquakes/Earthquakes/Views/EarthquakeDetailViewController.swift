//
//  EarthquakeDetailViewController.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import UIKit
import MapKit

@MainActor
final class EarthquakeDetailViewController: UIViewController {
    
    private let viewModel: EarthquakeDetailViewModel
    
    private lazy var mapView: MKMapView = {
        let map = MKMapView(frame: .zero)
        map.delegate = self
        map.showsUserLocation = false
        map.translatesAutoresizingMaskIntoConstraints = false
        return map
    }()
    
    private lazy var infoCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.15
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var magnitudeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 36, weight: .bold)
        label.textAlignment = .center
        label.textColor = .white
        label.backgroundColor = viewModel.isMajor ? .systemRed : .systemOrange
        label.layer.cornerRadius = 40
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var placeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.numberOfLines = 2
        label.textAlignment = .center
        return label
    }()
    
    private lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()
    
    private lazy var depthLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .tertiaryLabel
        label.textAlignment = .center
        return label
    }()
    
    private lazy var infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()
    
    init(viewModel: EarthquakeDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupMap()
        configureData()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "地震详情"
        
        view.addSubview(mapView)
        view.addSubview(infoCardView)
        
        infoCardView.addSubview(magnitudeLabel)
        infoCardView.addSubview(infoStackView)
        
        infoStackView.addArrangedSubview(placeLabel)
        infoStackView.addArrangedSubview(timeLabel)
        infoStackView.addArrangedSubview(depthLabel)
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            infoCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            infoCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            infoCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            infoCardView.heightAnchor.constraint(equalToConstant: 180),
            
            magnitudeLabel.topAnchor.constraint(equalTo: infoCardView.topAnchor, constant: 16),
            magnitudeLabel.centerXAnchor.constraint(equalTo: infoCardView.centerXAnchor),
            magnitudeLabel.widthAnchor.constraint(equalToConstant: 80),
            magnitudeLabel.heightAnchor.constraint(equalToConstant: 80),
            
            infoStackView.topAnchor.constraint(equalTo: magnitudeLabel.bottomAnchor, constant: 12),
            infoStackView.leadingAnchor.constraint(equalTo: infoCardView.leadingAnchor, constant: 16),
            infoStackView.trailingAnchor.constraint(equalTo: infoCardView.trailingAnchor, constant: -16),
            infoStackView.bottomAnchor.constraint(lessThanOrEqualTo: infoCardView.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupMap() {
        let region = viewModel.coordinateRegion
        mapView.setRegion(region, animated: false)
        
        let annotation = viewModel.annotation
        mapView.addAnnotation(annotation)
    }
    
    private func configureData() {
        magnitudeLabel.text = viewModel.formattedMagnitude
        placeLabel.text = viewModel.formattedPlace
        timeLabel.text = "发生时间: \(viewModel.formattedTime)"
        depthLabel.text = "震源深度: \(viewModel.formattedDepth)"
    }
}

extension EarthquakeDetailViewController: MKMapViewDelegate {
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard let earthquakeAnnotation = annotation as? EarthquakeAnnotation else { return nil }
        
        let identifier = "EarthquakeAnnotation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
        
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: earthquakeAnnotation, reuseIdentifier: identifier)
        } else {
            annotationView?.annotation = earthquakeAnnotation
        }
        
        if let markerView = annotationView as? MKMarkerAnnotationView {
            markerView.markerTintColor = earthquakeAnnotation.earthquake.isMajor ? .systemRed : .systemOrange
            markerView.glyphImage = UIImage(systemName: "exclamationmark.triangle.fill")
            markerView.canShowCallout = true
            
            let detailLabel = UILabel()
            detailLabel.numberOfLines = 2
            detailLabel.font = .systemFont(ofSize: 12)
            markerView.detailCalloutAccessoryView = detailLabel
        }
        
        return annotationView
    }
}
