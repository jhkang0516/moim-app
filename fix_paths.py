import sys
import os

project_path = "MoimApp.xcodeproj/project.pbxproj"
with open(project_path, 'r') as f:
    content = f.read()

# Replace the incorrect paths from the previous script
content = content.replace('path = ProfileSetupView.swift', 'path = Views/Auth/ProfileSetupView.swift')
content = content.replace('path = ProfileSetupViewModel.swift', 'path = ViewModels/ProfileSetupViewModel.swift')

with open(project_path, 'w') as f:
    f.write(content)

print("Fixed paths in Xcode project")
