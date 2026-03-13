import sys

filepath = r"d:\SmartSantren\smartsantren\lib\features\admin\presentation\pages\admin_dashboard_page.dart"

with open(filepath, 'r') as f:
    lines = f.readlines()

new_lines = []
skip = False

for i in range(len(lines)):
    line = lines[i]
    if "_buildActionButton(" in line and "'Set Target Global'" in lines[i+2]:
        skip = True
    
    if skip:
        if ")," in line and ("() => _showGlobalTargetDialog(context)," in lines[i-1]):
            skip = False
        continue
            
    new_lines.append(line)

with open(filepath, 'w') as f:
    f.writelines(new_lines)
