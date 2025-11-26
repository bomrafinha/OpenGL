#!/usr/bin/env python3
import os
import re
import sys

def remove_cpp_comments(content):
    def replacer(match):
        s = match.group(0)
        if s.startswith('/'):
            return " "
        else:
            return s
    pattern = re.compile(
        r'//.*?$|/\*.*?\*/|\'(?:\\.|[^\\\'])*\'|"(?:\\.|[^\\"])*"',
        re.DOTALL | re.MULTILINE
    )
    return pattern.sub(replacer, content)

def remove_glsl_comments(content):
    return remove_cpp_comments(content)

def process_file(filepath):
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if filepath.endswith(('.cpp', '.h')):
            new_content = remove_cpp_comments(content)
        elif filepath.endswith('.glsl'):
            new_content = remove_glsl_comments(content)
        else:
            return False
        
        if new_content != content:
            with open(filepath, 'w', encoding='utf-8') as f:
                f.write(new_content)
            print(f"Processado: {filepath}")
            return True
        else:
            print(f"Sem alterações: {filepath}")
            return False
    except Exception as e:
        print(f"Erro ao processar {filepath}: {e}")
        return False

def main():
    base_dir = '/home/rafinha/Projetos/Trabalho_CG_02'
    
    extensions = ['.cpp', '.h', '.glsl']
    files_processed = []
    
    for root, dirs, files in os.walk(base_dir):
        for file in files:
            if any(file.endswith(ext) for ext in extensions):
                filepath = os.path.join(root, file)
                if process_file(filepath):
                    files_processed.append(filepath)
    
    print(f"\n\nTotal de arquivos processados: {len(files_processed)}")
    for f in files_processed:
        print(f"  - {f}")

if __name__ == '__main__':
    main()
