const express = require('express');
const { exec } = require('child_process');
const fs = require('fs');
const path = require('path');
const app = express();

app.use(express.json());
app.use(express.static('public')); // HTML එක තියෙන තැන

app.post('/build-apk', async (req, res) => {
    const { appName, appUrl, viewMode } = req.body;
    const projectPath = path.join(__dirname, 'template_app');
    
    // Desktop Mode එකට අදාළ User Agent එකක් දාමු
    const desktopAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36";

    const config = {
        appId: `com.chalah.${appName.toLowerCase().replace(/\s/g, '')}`,
        appName: appName,
        webDir: "www",
        server: { 
            url: appUrl,
            // Desktop Mode නම් Desktop User Agent එක දානවා
            overrideUserAgent: viewMode === 'desktop' ? desktopAgent : undefined
        }
    };

    try {
        // 1. Config එක Update කරන්න
        fs.writeFileSync(path.join(projectPath, 'capacitor.config.json'), JSON.stringify(config));

        // 2. Build Commands (Android SDK සර්වර් එකේ තිබිය යුතුය)
        console.log(`Building APK for ${appName} in ${viewMode} mode...`);
        
        exec(`cd ${projectPath} && npx cap sync android && cd android && ./gradlew assembleDebug`, (err, stdout, stderr) => {
            if (err) {
                console.error(err);
                return res.status(500).send("Build error");
            }

            const apkPath = path.join(projectPath, 'android/app/build/outputs/apk/debug/app-debug.apk');
            res.download(apkPath);
        });
    } catch (e) {
        res.status(500).send(e.message);
    }
});

app.listen(3000, () => console.log('Server started on port 3000'));
