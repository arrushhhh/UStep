const functions = require('firebase-functions');
const admin = require('firebase-admin');
const axios = require('axios');
const Parser = require('rss-parser');

admin.initializeApp();
const db = admin.firestore();
const parser = new Parser();

// RSS источники университетов
const RSS_SOURCES = [
  {
    name: 'Nazarbayev University',
    url: 'https://nu.edu.kz/inf-media/nu-news/',
    category: 'admissions',
    icon: '🇰🇿'
  },
  {
    name: 'Harvard University',
    url: 'https://news.harvard.edu/gazette/',
    category: 'grants',
    icon: '🇺🇸'
  },
  {
    name: 'MIT',
    url: 'https://news.mit.edu/',
    category: 'admissions',
    icon: '🇺🇸'
  },
  {
    name: 'Oxford University',
    url: 'https://www.ox.ac.uk/news-and-events',
    category: 'deadline',
    icon: '🇬🇧'
  },
  {
    name: 'Cambridge University',
    url: 'https://www.cam.ac.uk/news',
    category: 'admissions',
    icon: '🇬🇧'
  }
];

// Cloud Function - Обновляет новости каждый час
exports.updateNews = functions.pubsub
  .schedule('every 1 hours')
  .timeZone('Asia/Almaty')
  .onRun(async (context) => {
    console.log('🔄 Starting news update...');
    
    const allNews = [];
    
    // Парсим каждый источник
    for (const source of RSS_SOURCES) {
      try {
        console.log(`📡 Fetching from ${source.name}...`);
        
        const feed = await parser.parseURL(source.url);
        
        // Берем последние 10 новостей
        const items = feed.items.slice(0, 10);
        
        for (const item of items) {
          const newsItem = {
            id: generateId(item.title),
            title: cleanText(item.title),
            subtitle: cleanText(item.contentSnippet || item.content),
            content: cleanText(item.content || item.contentSnippet),
            imageURL: extractImageURL(item) || 'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800',
            category: source.category,
            universityName: source.name,
            universityIcon: source.icon,
            link: item.link,
            date: item.pubDate || new Date().toISOString(),
            createdAt: admin.firestore.FieldValue.serverTimestamp()
          };
          
          allNews.push(newsItem);
        }
        
        console.log(`✅ Loaded ${items.length} news from ${source.name}`);
        
      } catch (error) {
        console.error(`❌ Error loading ${source.name}:`, error.message);
      }
    }
    
    // Сохраняем в Firestore
    const batch = db.batch();
    
    allNews.forEach(news => {
      const docRef = db.collection('news').doc(news.id);
      batch.set(docRef, news, { merge: true });
    });
    
    await batch.commit();
    
    console.log(`📰 Total saved: ${allNews.length} news items`);
    
    return null;
  });

// HTTP endpoint для ручного обновления
exports.manualUpdateNews = functions.https.onRequest(async (req, res) => {
  try {
    await exports.updateNews.run();
    res.json({ success: true, message: 'News updated successfully' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Helper Functions
function generateId(text) {
  return text.toLowerCase()
    .replace(/[^\w\s]/gi, '')
    .replace(/\s+/g, '-')
    .substring(0, 50);
}

function cleanText(text) {
  if (!text) return '';
  return text
    .replace(/<[^>]*>/g, '')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&quot;/g, '"')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .trim();
}

function extractImageURL(item) {
  // Попробуем найти картинку в разных местах
  if (item.enclosure && item.enclosure.url) {
    return item.enclosure.url;
  }
  
  if (item['media:content'] && item['media:content'].$ && item['media:content'].$.url) {
    return item['media:content'].$.url;
  }
  
  // Ищем в content
  const imgMatch = item.content?.match(/<img[^>]+src="([^">]+)"/);
  if (imgMatch) {
    return imgMatch[1];
  }
  
  return null;
}