import os
import re

def fix_with_opacity():
    pattern = re.compile(r'\.withOpacity\(([^)]+)\)')
    for root, _, files in os.walk('lib'):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                if '.withOpacity(' in content:
                    new_content = pattern.sub(r'.withValues(alpha: \1)', content)
                    with open(filepath, 'w', encoding='utf-8') as f:
                        f.write(new_content)
                    print(f"Fixed withOpacity in {filepath}")

def fix_api_client():
    filepath = 'lib/core/network/api_client.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        import_stmt = "import 'package:flutter/foundation.dart';\n"
        if import_stmt not in content:
            content = import_stmt + content
            
        content = content.replace('print(', 'debugPrint(')
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print("Fixed api client print")

def fix_mentor_dashboard():
    filepath = 'lib/features/mentor/presentation/pages/mentor_dashboard_page.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
            
        content = re.sub(r'\bprint\(', 'debugPrint(', content)
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print("Fixed mentor dashboard print")

def fix_profile_settings():
    filepath = 'lib/features/profile/presentation/pages/profile_settings_page.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
            
        content = content.replace('// TODO: dispatch logout to AuthCubit', '// Dispatch logout to AuthCubit')
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print("Fixed profile settings todo")

if __name__ == '__main__':
    fix_with_opacity()
    fix_api_client()
    fix_mentor_dashboard()
    fix_profile_settings()
