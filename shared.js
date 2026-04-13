var CFG = {
  url:  'https://kcasabxrszhtjmmqifof.supabase.co',
  key:  'sb_publishable_CmauUxCsoigTixtPOWdReg_JeaodxPt',
  pass: 'admin123'
};

var h = React.createElement;
var useState = React.useState;
var useEffect = React.useEffect;
var useRef = React.useRef;

var configured = CFG.url !== 'YOUR_SUPABASE_URL';
var sb = configured ? supabase.createClient(CFG.url, CFG.key) : null;

/* ── DB helpers ── */
function dbGet(table){
  if(!sb) return Promise.resolve([]);
  return sb.from(table).select('*').order('created_at',{ascending:false}).then(function(r){return r.data||[];});
}
function dbGetAsc(table,col){
  col=col||'name';
  if(!sb) return Promise.resolve([]);
  return sb.from(table).select('*').order(col,{ascending:true}).then(function(r){return r.data||[];});
}
function dbInsert(table,payload){
  if(!sb) return Promise.resolve({error:null});
  return sb.from(table).insert([payload]).select();
}
function dbUpdate(table,id,payload){
  if(!sb) return Promise.resolve({error:null});
  return sb.from(table).update(payload).eq('id',id);
}
function dbDelete(table,id){
  if(!sb) return Promise.resolve({});
  return sb.from(table).delete().eq('id',id);
}
function uploadFile(file,bucket){
  if(!sb) return Promise.reject(new Error('Not configured'));
  var ext=file.name.split('.').pop();
  var path=Date.now()+'-'+Math.random().toString(36).slice(2)+'.'+ext;
  return sb.storage.from(bucket).upload(path,file,{upsert:false}).then(function(r){
    if(r.error) throw r.error;
    var pub=sb.storage.from(bucket).getPublicUrl(path);
    return {url:pub.data.publicUrl,storagePath:path};
  });
}

/* ── Micro components ── */
function Spin(){ return h('span',{className:'spin'}); }

function Msg(p){
  return p.text ? h('div',{className:'alert alert-'+p.type},p.text) : null;
}

function FileUpload(p){
  var ref=useRef();
  var _n=useState(''); var name=_n[0]; var setName=_n[1];
  function pick(e){
    var files=Array.from(e.target.files); if(!files.length) return;
    if(p.multiple){
      setName(files.length + ' files selected');
      p.onFiles(files);
    } else {
      setName(files[0].name);
      p.onFile(files[0]);
    }
  }
  return h('div',{className:'upload-area',onClick:function(){ref.current.click();}},
    h('input',{type:'file',accept:'image/*',ref:ref,onChange:pick,multiple:!!p.multiple}),
    p.preview
      ? h('img',{src:p.preview,className:'upload-preview',alt:'preview',onClick:function(e){e.stopPropagation();}})
      : h('div',{className:'ua-icon'},'📁'),
    h('p',null,p.label||(p.multiple ? 'Click to browse or drop multiple images' : 'Click to browse or drop an image')),
    name && h('div',{className:'ua-name'},name)
  );
}

function ConfigBanner(){
  return h('div',{className:'config-banner'},
    h('strong',null,'⚙️ Setup required: '),
    'Open this HTML file and replace ',
    h('code',null,'YOUR_SUPABASE_URL'),', ',
    h('code',null,'YOUR_SUPABASE_ANON_KEY'),', and the admin password near the top of the script ',
    'with your real values. Run ',h('code',null,'supabase-setup.sql'),' in your Supabase SQL editor first.'
  );
}

function Nav(p){
  var links=[
    {k:'index.html',l:'Home'},{k:'about.html',l:'About'},
    {k:'portfolio.html',l:'Portfolio'},{k:'personalities.html',l:'Personalities'},
    {k:'booking.html',l:'Book a Session'},
  ];
  return h('nav',null,
    h('div',{className:'logo',onClick:function(){window.location.href='index.html';}},'\u{1F4F7}\u00A0Lumi\u00E8re'),
    h('ul',{className:'nav-links'},
      links.map(function(l){
        var active = window.location.pathname.endsWith(l.k) || (l.k === 'index.html' && (window.location.pathname === '/' || window.location.pathname.endsWith('/')));
        return h('li',{key:l.k},
          h('a',{className:active?'active':'',href:l.k},l.l)
        );
      })
    )
  );
}

function Footer(){
  return h('footer',null,
    h('div',{className:'fl'},'Lumi\u00E8re'),
    h('p',null,'\u00A9 '+new Date().getFullYear()+' Lumi\u00E8re Photography \u00B7 All rights reserved')
  );
}

function AdminLink() {
  return h('div',{
    style:{textAlign:'center',padding:'8px',background:'var(--cream)',fontSize:11,color:'var(--muted)',letterSpacing:'.1em',cursor:'pointer'},
    onClick:function(){window.location.href='admin.html';}
  },'Admin \u00B7');
}
