import sys
import os
import uuid
import re

project_path = "/Users/kangjunhyeon/Desktop/모임만들기/MoimApp.xcodeproj/project.pbxproj"
with open(project_path, 'r') as f:
    content = f.read()

def gen_id():
    return str(uuid.uuid4()).upper().replace('-', '')[:24]

view_id = gen_id()
view_file_id = gen_id()

# Add PBXBuildFile entries
build_files = f"""
{view_id} /* ProfileEditView.swift in Sources */ = {{isa = PBXBuildFile; fileRef = {view_file_id} /* ProfileEditView.swift */; }};
"""
content = content.replace("/* End PBXBuildFile section */", build_files + "/* End PBXBuildFile section */")

# Add PBXFileReference entries
file_refs = f"""
{view_file_id} /* ProfileEditView.swift */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = MoimApp/Views/Main/ProfileEditView.swift; sourceTree = "<group>"; }};
"""
content = content.replace("/* End PBXFileReference section */", file_refs + "/* End PBXFileReference section */")

# Add to PBXGroup
main_group_match = re.search(r'/\* MoimApp \*/ = {\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \(\n', content)
if main_group_match:
    content = content[:main_group_match.end()] + f"\t\t\t\t{view_file_id} /* ProfileEditView.swift */,\n" + content[main_group_match.end():]

# Add to PBXSourcesBuildPhase
sources_match = re.search(r'isa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = [0-9]+;\n\t\t\tfiles = \(\n', content)
if sources_match:
    content = content[:sources_match.end()] + f"\t\t\t\t{view_id} /* ProfileEditView.swift in Sources */,\n" + content[sources_match.end():]

with open(project_path, 'w') as f:
    f.write(content)

print("Added ProfileEditView to Xcode project")
