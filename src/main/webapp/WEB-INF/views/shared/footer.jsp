  </div><!-- /content -->
</div><!-- /main -->

<div class="toast" id="toast"></div>

<script>
const LOGO_LIGHT='https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png';
const LOGO_DARK='https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain__store01_zyytpm.png';

function applyTheme(t){
  const logo=document.getElementById('sidebarLogo');
  const icon=document.getElementById('themeIcon');
  const text=document.getElementById('themeText');
  if(t==='dark'){
    document.body.setAttribute('data-theme','dark');
    if(icon){ icon.className='fa-solid fa-sun'; }
    if(text) text.textContent='Modo Claro';
    if(logo) logo.src=LOGO_DARK;
  } else {
    document.body.removeAttribute('data-theme');
    if(icon){ icon.className='fa-solid fa-moon'; }
    if(text) text.textContent='Modo Oscuro';
    if(logo) logo.src=LOGO_LIGHT;
  }
}
applyTheme(localStorage.getItem('theme')||'light');
document.getElementById('themeToggle').addEventListener('click',()=>{
  const cur=document.body.getAttribute('data-theme')==='dark'?'dark':'light';
  const next=cur==='dark'?'light':'dark';
  applyTheme(next); localStorage.setItem('theme',next);
});

function toggleSidebar(){
  document.getElementById('sidebar').classList.toggle('open');
  document.getElementById('overlay').classList.toggle('active');
}
function closeSidebar(){
  document.getElementById('sidebar').classList.remove('open');
  document.getElementById('overlay').classList.remove('active');
}

let toastTimer;
function showToast(msg,type='success'){
  const t=document.getElementById('toast');
  t.textContent=msg;
  t.className='toast toast-'+type+' show';
  clearTimeout(toastTimer);
  toastTimer=setTimeout(()=>t.classList.remove('show'),3500);
}

function openModal(id){ document.getElementById(id).classList.add('active'); }
function closeModal(id){ document.getElementById(id).classList.remove('active'); }
</script>
</body>
</html>
