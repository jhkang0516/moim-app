import sys
import os

project_path = "MoimApp.xcodeproj/project.pbxproj"
with open(project_path, 'r') as f:
    content = f.read()

# Generate UUIDs
import uuid
def gen_id():
    return str(uuid.uuid4()).upper().replace('-', '')[:24]

view_id = gen_id()
view_file_id = gen_id()
vm_id = gen_id()
vm_file_id = gen_id()

# Add PBXBuildFile entries
build_files = f"""
{view_id} /* ProfileSetupView.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {view_file_id} /* ProfileSetupView.swift */; }};
{vm_id} /* ProfileSetupViewModel.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {vm_file_id} /* ProfileSetupViewModel.swift */; }};
"""
content = content.replace("/* End PBXBuildFile section */", build_files + "/* End PBXBuildFile section */")

# Add PBXFileReference entries
file_refs = f"""
{view_file_id} /* ProfileSetupView.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ProfileSetupView.swift; sourceTree = "<group>"; }};
{vm_file_id} /* ProfileSetupViewModel.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ProfileSetupViewModel.swift; sourceTree = "<group>"; }};
"""
content = content.replace("/* End PBXFileReference section */", file_refs + "/* End PBXFileReference section */")

# Add to PBXGroup (Find Auth inside Views, and ViewModels)
# Simplified approach: just put them in the main MoimApp group if we can't parse easily. Let's find the main group id.
import re
main_group_match = re.search(r'/\* MoimApp \*/ = {\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \(\n', content)
if main_group_match:
    content = content[:main_group_match.end()] + f"\t\t\t\t{view_file_id} /* ProfileSetupView.swift */,\n\t\t\t\t{vm_file_id} /* ProfileSetupViewModel.swift */,\n" + content[main_group_match.end():]

# Add to PBXSourcesBuildPhase
sources_match = re.search(r'isa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = [0-9]+;\n\t\t\tfiles = \(\n', content)
if sources_match:
    content = content[:sources_match.end()] + f"\t\t\t\t{view_id} /* ProfileSetupView.swift in Sources */,\n\t\t\t\t{vm_id} /* ProfileSetupViewModel.swift in Sources */,\n" + content[sources_match.end():]

with open(project_path, 'w') as f:
    f.write(content)

print("Added files to Xcode project")
