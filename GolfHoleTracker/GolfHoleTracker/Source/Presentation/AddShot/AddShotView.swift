//
//  AddShotView.swift
//  GolfHoleTracker
//
//  Created by evgeniyf on 24.02.2026.
//

import SwiftUI
import CoreLocation

private enum Constants {
    static let title = "Enter New Shot Coordinates"
    static let latTitle = "Latitude"
    static let lonTitle = "Longitude"
    static let addShotTitle = "Add shot"
}

struct AddShotView: View {
    
    @State private var latitude: String = ""
    @State private var longitude: String = ""
    
    @Environment(\.dismiss) private var dismiss
    var onDismiss: (CLLocationCoordinate2D) -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            
            VStack(spacing: 16) {
                
                TextField(Constants.latTitle, text: $latitude)
                    .keyboardType(.default)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: latitude) {
                        latitude = $0.coordinateFiltered
                    }
                
                TextField(Constants.lonTitle, text: $longitude)
                    .keyboardType(.default)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: longitude) {
                        longitude = $0.coordinateFiltered
                    }
            }
            
            Spacer()
            
            Button(action: {
                onDismiss(.init(latitude: Double(latitude) ?? 0,
                                longitude: Double(longitude) ?? 0))
                dismiss()
            }) {
                Text(Constants.addShotTitle)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding()
        .navigationTitle(Constants.title)
    }
    
}

// MARK: - Private extension for filter

private extension String {
    
    var coordinateFiltered: String {
        let allowed = "-0123456789.,"
        
        var filtered = replacingOccurrences(of: ",", with: ".")
                            .filter { allowed.contains($0) }
        
        
        let components = filtered.components(separatedBy: ".")
        if components.count > 2 {
            filtered = components[0] + "." + components[1]
        }
        
        return String(filtered)
    }
}

#Preview {
    AddShotView(onDismiss: { _ in })
}
