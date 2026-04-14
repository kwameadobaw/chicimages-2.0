const fs = require('fs');
const path = require('path');

const sharedJsPath = path.join(__dirname, 'shared.js');
let content = fs.readFileSync(sharedJsPath, 'utf8');

// Replace placeholders with actual environment variables
const replacements = {
  '__SUPABASE_URL__': process.env.SUPABASE_URL,
  '__SUPABASE_KEY__': process.env.SUPABASE_KEY,
  '__ADMIN_PASS__': process.env.ADMIN_PASSWORD
};

for (const [placeholder, value] of Object.entries(replacements)) {
  if (value) {
    content = content.split(placeholder).join(value);
  } else {
    console.warn(`Warning: Environment variable for ${placeholder} is not set.`);
  }
}

fs.writeFileSync(sharedJsPath, content);
console.log('Environment variables injected into shared.js');
