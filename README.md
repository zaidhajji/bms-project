# Créer le .gitignore
cat > .gitignore << 'EOF'
# Vivado
*.runs/
*.cache/
*.hw/
*.sim/
*.gen/
*.ip_user_files/
*.jou
*.log
*.str
*.dcp
*.bit
*.ltx
.Xil/

# Vitis
*.elf
*.o
*.d
workspace/
Debug/
Release/

# Système
.DS_Store
Thumbs.db
*~
EOF

# Créer le README.md (copie-colle le contenu de mon message précédent)
nano README.md
# (colle le contenu, Ctrl+O pour sauvegarder, Ctrl+X pour quitter)

# Initialiser Git
git init
git config user.name "Zaid Hajji"
git config user.email "ton.email@example.com"
git add .
git commit -m "Initial commit: BMS project (VHDL + testbenches + report)"
git branch -M main
git remote add origin https://github.com/zaidhajji/bms-project.git
git push -u origin main
