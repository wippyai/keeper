const __vite__mapDeps=(i,m=__vite__mapDeps,d=(m.f||(m.f=["./assets/dashboard-DFoEHUJf.js","./assets/index-kJ3bsOU1.js","./assets/pm-Dj_62FpQ.js","./assets/dataflows-Dr2Ef8bh.js","./assets/tasks-CxgCqZXy.js","./assets/changelog-kS_NZw1C.js","./assets/logger-Cq9hvQPy.js","./assets/knowledge-iW30SVUZ.js","./assets/utils-K9_dVp9P.js","./assets/workflow-BnPrisCC.js","./assets/sessions-BrMpENKd.js","./assets/PageHeader.vue_vue_type_script_setup_true_lang-x-0LZxLa.js","./assets/session-detail-DUwJsaap.js","./assets/MarkdownContent-D9kwmD8M.js","./assets/DetailPanel.vue_vue_type_script_setup_true_lang-B115sO7W.js","./assets/JsonBlock.vue_vue_type_script_setup_true_lang-D4lkhHol.js","./assets/agents-CuZDhj5g.js","./assets/EntryDetailPanel-Bg-7l0js.js","./assets/models-BBt6pDU1.js","./assets/tools-page-z_6pRKtR.js","./assets/traits-CHkCFo2a.js","./assets/endpoints-Va7stiZG.js","./assets/policies-CiQqeOPz.js","./assets/structure-BbhYKLSH.js","./assets/dataflow-detail-BQdOHMux.js","./assets/plugin-page-78CA4jh7.js","./assets/PluginHost-DUK2xtKt.js","./assets/logger-CJ4vPYnn.js","./assets/activity-BTPuvvNP.js","./assets/system-Ba_7tip8.js","./assets/tests-Bnp6FmdU.js","./assets/settings-86u394KL.js","./assets/settings-environment-DV741d7r.js","./assets/settings-registry-CUu_UwsG.js","./assets/settings-hub-Btp-paqx.js","./assets/HubInstallWarnings.vue_vue_type_script_setup_true_lang-B82p34OQ.js","./assets/settings-hub-module-BPZ90Qdx.js","./assets/knowledge-CNYfWD5I.js","./assets/components-CAFXWNtq.js","./assets/tasks-C61-GdIs.js","./assets/task-detail-CJDW_lQj.js","./assets/changes-TmAczQ0I.js"])))=>i.map(i=>d[i]);
import{Icon as G,addCollection as $o}from"@iconify/vue";import{createPinia as ko}from"pinia";import{ref as R,readonly as Po,getCurrentInstance as dn,onMounted as Bn,nextTick as xo,watch as Ve,reactive as Oo,useId as To,mergeProps as ee,openBlock as x,createElementBlock as L,createElementVNode as V,renderSlot as Ge,createTextVNode as He,toDisplayString as Q,resolveComponent as Ht,resolveDirective as Co,withDirectives as Eo,createBlock as Ce,resolveDynamicComponent as Ao,withCtx as We,createCommentVNode as Z,normalizeClass as Ee,inject as Ot,defineComponent as Ne,createVNode as I,unref as E,Fragment as et,renderList as tt,Teleport as Lo,withModifiers as No,withKeys as cn,normalizeStyle as qt,computed as K,onUnmounted as jo,h as Ye,createApp as Io}from"vue";import{useRouter as Wn,useRoute as Do,createMemoryHistory as Ro,createRouter as Mo,RouterLink as Vo}from"vue-router";import{host as kt,on as Bo,setLocalRouter as Wo}from"@wippy-fe/proxy";(function(){const t=document.createElement("link").relList;if(t&&t.supports&&t.supports("modulepreload"))return;for(const r of document.querySelectorAll('link[rel="modulepreload"]'))o(r);new MutationObserver(r=>{for(const a of r)if(a.type==="childList")for(const s of a.addedNodes)s.tagName==="LINK"&&s.rel==="modulepreload"&&o(s)}).observe(document,{childList:!0,subtree:!0});function n(r){const a={};return r.integrity&&(a.integrity=r.integrity),r.referrerPolicy&&(a.referrerPolicy=r.referrerPolicy),r.crossOrigin==="use-credentials"?a.credentials="include":r.crossOrigin==="anonymous"?a.credentials="omit":a.credentials="same-origin",a}function o(r){if(r.ep)return;r.ep=!0;const a=n(r);fetch(r.href,a)}})();var Uo=Object.defineProperty,pn=Object.getOwnPropertySymbols,zo=Object.prototype.hasOwnProperty,Ho=Object.prototype.propertyIsEnumerable,mn=(e,t,n)=>t in e?Uo(e,t,{enumerable:!0,configurable:!0,writable:!0,value:n}):e[t]=n,qo=(e,t)=>{for(var n in t||(t={}))zo.call(t,n)&&mn(e,n,t[n]);if(pn)for(var n of pn(t))Ho.call(t,n)&&mn(e,n,t[n]);return e};function je(e){return e==null||e===""||Array.isArray(e)&&e.length===0||!(e instanceof Date)&&typeof e=="object"&&Object.keys(e).length===0}function Kt(e,t,n=new WeakSet){if(e===t)return!0;if(!e||!t||typeof e!="object"||typeof t!="object"||n.has(e)||n.has(t))return!1;n.add(e).add(t);let o=Array.isArray(e),r=Array.isArray(t),a,s,l;if(o&&r){if(s=e.length,s!=t.length)return!1;for(a=s;a--!==0;)if(!Kt(e[a],t[a],n))return!1;return!0}if(o!=r)return!1;let i=e instanceof Date,u=t instanceof Date;if(i!=u)return!1;if(i&&u)return e.getTime()==t.getTime();let d=e instanceof RegExp,c=t instanceof RegExp;if(d!=c)return!1;if(d&&c)return e.toString()==t.toString();let p=Object.keys(e);if(s=p.length,s!==Object.keys(t).length)return!1;for(a=s;a--!==0;)if(!Object.prototype.hasOwnProperty.call(t,p[a]))return!1;for(a=s;a--!==0;)if(l=p[a],!Kt(e[l],t[l],n))return!1;return!0}function Ko(e,t){return Kt(e,t)}function Tt(e){return typeof e=="function"&&"call"in e&&"apply"in e}function D(e){return!je(e)}function fn(e,t){if(!e||!t)return null;try{let n=e[t];if(D(n))return n}catch{}if(Object.keys(e).length){if(Tt(t))return t(e);if(t.indexOf(".")===-1)return e[t];{let n=t.split("."),o=e;for(let r=0,a=n.length;r<a;++r){if(o==null)return null;o=o[n[r]]}return o}}return null}function ns(e,t,n){return n?fn(e,n)===fn(t,n):Ko(e,t)}function _e(e,t=!0){return e instanceof Object&&e.constructor===Object&&(t||Object.keys(e).length!==0)}function Un(e={},t={}){let n=qo({},e);return Object.keys(t).forEach(o=>{let r=o;_e(t[r])&&r in e&&_e(e[r])?n[r]=Un(e[r],t[r]):n[r]=t[r]}),n}function Fo(...e){return e.reduce((t,n,o)=>o===0?n:Un(t,n),{})}function os(e,t){let n=-1;if(D(e))try{n=e.findLastIndex(t)}catch{n=e.lastIndexOf([...e].reverse().find(t))}return n}function ae(e,...t){return Tt(e)?e(...t):e}function te(e,t=!0){return typeof e=="string"&&(t||e!=="")}function ye(e){return te(e)?e.replace(/(-|_)/g,"").toLowerCase():e}function nn(e,t="",n={}){let o=ye(t).split("."),r=o.shift();if(r){if(_e(e)){let a=Object.keys(e).find(s=>ye(s)===r)||"";return nn(ae(e[a],n),o.join("."),n)}return}return ae(e,n)}function zn(e,t=!0){return Array.isArray(e)&&(t||e.length!==0)}function Go(e){return D(e)&&!isNaN(e)}function Ae(e,t){if(t){let n=t.test(e);return t.lastIndex=0,n}return!1}function Yo(...e){return Fo(...e)}function Ze(e){return e&&e.replace(/\/\*(?:(?!\*\/)[\s\S])*\*\/|[\r\n\t]+/g,"").replace(/ {2,}/g," ").replace(/ ([{:}]) /g,"$1").replace(/([;,]) /g,"$1").replace(/ !/g,"!").replace(/: /g,":").trim()}function Qo(e){return te(e,!1)?e[0].toUpperCase()+e.slice(1):e}function Hn(e){return te(e)?e.replace(/(_)/g,"-").replace(/([a-z])([A-Z])/g,"$1-$2").toLowerCase():e}function qn(){let e=new Map;return{on(t,n){let o=e.get(t);return o?o.push(n):o=[n],e.set(t,o),this},off(t,n){let o=e.get(t);return o&&o.splice(o.indexOf(n)>>>0,1),this},emit(t,n){let o=e.get(t);o&&o.forEach(r=>{r(n)})},clear(){e.clear()}}}function Je(...e){if(e){let t=[];for(let n=0;n<e.length;n++){let o=e[n];if(!o)continue;let r=typeof o;if(r==="string"||r==="number")t.push(o);else if(r==="object"){let a=Array.isArray(o)?[Je(...o)]:Object.entries(o).map(([s,l])=>l?s:void 0);t=a.length?t.concat(a.filter(s=>!!s)):t}}return t.join(" ").trim()}}function Zo(e,t){return e?e.classList?e.classList.contains(t):new RegExp("(^| )"+t+"( |$)","gi").test(e.className):!1}function Ft(e,t){if(e&&t){let n=o=>{Zo(e,o)||(e.classList?e.classList.add(o):e.className+=" "+o)};[t].flat().filter(Boolean).forEach(o=>o.split(" ").forEach(n))}}function Jo(){return window.innerWidth-document.documentElement.offsetWidth}function rs(e){typeof e=="string"?Ft(document.body,e||"p-overflow-hidden"):(e!=null&&e.variableName&&document.body.style.setProperty(e.variableName,Jo()+"px"),Ft(document.body,e?.className||"p-overflow-hidden"))}function Xe(e,t){if(e&&t){let n=o=>{e.classList?e.classList.remove(o):e.className=e.className.replace(new RegExp("(^|\\b)"+o.split(" ").join("|")+"(\\b|$)","gi")," ")};[t].flat().filter(Boolean).forEach(o=>o.split(" ").forEach(n))}}function as(e){typeof e=="string"?Xe(document.body,e||"p-overflow-hidden"):(e!=null&&e.variableName&&document.body.style.removeProperty(e.variableName),Xe(document.body,e?.className||"p-overflow-hidden"))}function Gt(e){for(let t of document?.styleSheets)try{for(let n of t?.cssRules)for(let o of n?.style)if(e.test(o))return{name:o,value:n.style.getPropertyValue(o).trim()}}catch{}return null}function Kn(e){let t={width:0,height:0};if(e){let[n,o]=[e.style.visibility,e.style.display],r=e.getBoundingClientRect();e.style.visibility="hidden",e.style.display="block",t.width=r.width||e.offsetWidth,t.height=r.height||e.offsetHeight,e.style.display=o,e.style.visibility=n}return t}function Fn(){let e=window,t=document,n=t.documentElement,o=t.getElementsByTagName("body")[0],r=e.innerWidth||n.clientWidth||o.clientWidth,a=e.innerHeight||n.clientHeight||o.clientHeight;return{width:r,height:a}}function Yt(e){return e?Math.abs(e.scrollLeft):0}function Xo(){let e=document.documentElement;return(window.pageXOffset||Yt(e))-(e.clientLeft||0)}function er(){let e=document.documentElement;return(window.pageYOffset||e.scrollTop)-(e.clientTop||0)}function tr(e){return e?getComputedStyle(e).direction==="rtl":!1}function is(e,t,n=!0){var o,r,a,s;if(e){let l=e.offsetParent?{width:e.offsetWidth,height:e.offsetHeight}:Kn(e),i=l.height,u=l.width,d=t.offsetHeight,c=t.offsetWidth,p=t.getBoundingClientRect(),m=er(),b=Xo(),y=Fn(),g,_,$="top";p.top+d+i>y.height?(g=p.top+m-i,$="bottom",g<0&&(g=m)):g=d+p.top+m,p.left+u>y.width?_=Math.max(0,p.left+b+c-u):_=p.left+b,tr(e)?e.style.insetInlineEnd=_+"px":e.style.insetInlineStart=_+"px",e.style.top=g+"px",e.style.transformOrigin=$,n&&(e.style.marginTop=$==="bottom"?`calc(${(r=(o=Gt(/-anchor-gutter$/))==null?void 0:o.value)!=null?r:"2px"} * -1)`:(s=(a=Gt(/-anchor-gutter$/))==null?void 0:a.value)!=null?s:"")}}function ss(e,t){e&&(typeof t=="string"?e.style.cssText=t:Object.entries(t||{}).forEach(([n,o])=>e.style[n]=o))}function nr(e,t){return e instanceof HTMLElement?e.offsetWidth:0}function ls(e,t,n=!0,o=void 0){var r;if(e){let a=e.offsetParent?{width:e.offsetWidth,height:e.offsetHeight}:Kn(e),s=t.offsetHeight,l=t.getBoundingClientRect(),i=Fn(),u,d,c=o??"top";if(!o&&l.top+s+a.height>i.height?(u=-1*a.height,c="bottom",l.top+u<0&&(u=-1*l.top)):u=s,a.width>i.width?d=l.left*-1:l.left+a.width>i.width?d=(l.left+a.width-i.width)*-1:d=0,e.style.top=u+"px",e.style.insetInlineStart=d+"px",e.style.transformOrigin=c,n){let p=(r=Gt(/-anchor-gutter$/))==null?void 0:r.value;e.style.marginTop=c==="bottom"?`calc(${p??"2px"} * -1)`:p??""}}}function Gn(e){if(e){let t=e.parentNode;return t&&t instanceof ShadowRoot&&t.host&&(t=t.host),t}return null}function or(e){return!!(e!==null&&typeof e<"u"&&e.nodeName&&Gn(e))}function Ie(e){return typeof Element<"u"?e instanceof Element:e!==null&&typeof e=="object"&&e.nodeType===1&&typeof e.nodeName=="string"}function Pt(e,t={}){if(Ie(e)){let n=(o,r)=>{var a,s;let l=(a=e?.$attrs)!=null&&a[o]?[(s=e?.$attrs)==null?void 0:s[o]]:[];return[r].flat().reduce((i,u)=>{if(u!=null){let d=typeof u;if(d==="string"||d==="number")i.push(u);else if(d==="object"){let c=Array.isArray(u)?n(o,u):Object.entries(u).map(([p,m])=>o==="style"&&(m||m===0)?`${p.replace(/([a-z])([A-Z])/g,"$1-$2").toLowerCase()}:${m}`:m?p:void 0);i=c.length?i.concat(c.filter(p=>!!p)):i}}return i},l)};Object.entries(t).forEach(([o,r])=>{if(r!=null){let a=o.match(/^on(.+)/);a?e.addEventListener(a[1].toLowerCase(),r):o==="p-bind"||o==="pBind"?Pt(e,r):(r=o==="class"?[...new Set(n("class",r))].join(" ").trim():o==="style"?n("style",r).join(";").trim():r,(e.$attrs=e.$attrs||{})&&(e.$attrs[o]=r),e.setAttribute(o,r))}})}}function rr(e,t={},...n){{let o=document.createElement(e);return Pt(o,t),o.append(...n),o}}function ar(e,t){return Ie(e)?Array.from(e.querySelectorAll(t)):[]}function Yn(e,t){return Ie(e)?e.matches(t)?e:e.querySelector(t):null}function us(e,t){e&&document.activeElement!==e&&e.focus(t)}function ir(e,t){if(Ie(e)){let n=e.getAttribute(t);return isNaN(n)?n==="true"||n==="false"?n==="true":n:+n}}function Qn(e,t=""){let n=ar(e,`button:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [href]:not([tabindex = "-1"]):not([style*="display:none"]):not([hidden])${t},
            input:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            select:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            textarea:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [tabIndex]:not([tabIndex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [contenteditable]:not([tabIndex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t}`),o=[];for(let r of n)getComputedStyle(r).display!="none"&&getComputedStyle(r).visibility!="hidden"&&o.push(r);return o}function ds(e,t){let n=Qn(e,t);return n.length>0?n[0]:null}function bn(e){if(e){let t=e.offsetHeight,n=getComputedStyle(e);return t-=parseFloat(n.paddingTop)+parseFloat(n.paddingBottom)+parseFloat(n.borderTopWidth)+parseFloat(n.borderBottomWidth),t}return 0}function cs(e,t){let n=Qn(e,t);return n.length>0?n[n.length-1]:null}function sr(e){if(e){let t=e.getBoundingClientRect();return{top:t.top+(window.pageYOffset||document.documentElement.scrollTop||document.body.scrollTop||0),left:t.left+(window.pageXOffset||Yt(document.documentElement)||Yt(document.body)||0)}}return{top:"auto",left:"auto"}}function lr(e,t){return e?e.offsetHeight:0}function Zn(e,t=[]){let n=Gn(e);return n===null?t:Zn(n,t.concat([n]))}function ps(e){let t=[];if(e){let n=Zn(e),o=/(auto|scroll)/,r=a=>{try{let s=window.getComputedStyle(a,null);return o.test(s.getPropertyValue("overflow"))||o.test(s.getPropertyValue("overflowX"))||o.test(s.getPropertyValue("overflowY"))}catch{return!1}};for(let a of n){let s=a.nodeType===1&&a.dataset.scrollselectors;if(s){let l=s.split(",");for(let i of l){let u=Yn(a,i);u&&r(u)&&t.push(u)}}a.nodeType!==9&&r(a)&&t.push(a)}}return t}function vn(e){if(e){let t=e.offsetWidth,n=getComputedStyle(e);return t-=parseFloat(n.paddingLeft)+parseFloat(n.paddingRight)+parseFloat(n.borderLeftWidth)+parseFloat(n.borderRightWidth),t}return 0}function ur(){return!!(typeof window<"u"&&window.document&&window.document.createElement)}function ms(e,t=""){return Ie(e)?e.matches(`button:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [href][clientHeight][clientWidth]:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            input:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            select:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            textarea:not([tabindex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [tabIndex]:not([tabIndex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t},
            [contenteditable]:not([tabIndex = "-1"]):not([disabled]):not([style*="display:none"]):not([hidden])${t}`):!1}function fs(e){return!!(e&&e.offsetParent!=null)}function bs(){return"ontouchstart"in window||navigator.maxTouchPoints>0||navigator.msMaxTouchPoints>0}function dr(e,t="",n){Ie(e)&&n!==null&&n!==void 0&&e.setAttribute(t,n)}var ht={};function cr(e="pui_id_"){return Object.hasOwn(ht,e)||(ht[e]=0),ht[e]++,`${e}${ht[e]}`}var pr=Object.defineProperty,mr=Object.defineProperties,fr=Object.getOwnPropertyDescriptors,xt=Object.getOwnPropertySymbols,Jn=Object.prototype.hasOwnProperty,Xn=Object.prototype.propertyIsEnumerable,gn=(e,t,n)=>t in e?pr(e,t,{enumerable:!0,configurable:!0,writable:!0,value:n}):e[t]=n,pe=(e,t)=>{for(var n in t||(t={}))Jn.call(t,n)&&gn(e,n,t[n]);if(xt)for(var n of xt(t))Xn.call(t,n)&&gn(e,n,t[n]);return e},Bt=(e,t)=>mr(e,fr(t)),we=(e,t)=>{var n={};for(var o in e)Jn.call(e,o)&&t.indexOf(o)<0&&(n[o]=e[o]);if(e!=null&&xt)for(var o of xt(e))t.indexOf(o)<0&&Xn.call(e,o)&&(n[o]=e[o]);return n},br=qn(),q=br,nt=/{([^}]*)}/g,eo=/(\d+\s+[\+\-\*\/]\s+\d+)/g,to=/var\([^)]+\)/g;function hn(e){return te(e)?e.replace(/[A-Z]/g,(t,n)=>n===0?t:"."+t.toLowerCase()).toLowerCase():e}function vr(e){return _e(e)&&e.hasOwnProperty("$value")&&e.hasOwnProperty("$type")?e.$value:e}function gr(e){return e.replaceAll(/ /g,"").replace(/[^\w]/g,"-")}function Qt(e="",t=""){return gr(`${te(e,!1)&&te(t,!1)?`${e}-`:e}${t}`)}function no(e="",t=""){return`--${Qt(e,t)}`}function hr(e=""){let t=(e.match(/{/g)||[]).length,n=(e.match(/}/g)||[]).length;return(t+n)%2!==0}function oo(e,t="",n="",o=[],r){if(te(e)){let a=e.trim();if(hr(a))return;if(Ae(a,nt)){let s=a.replaceAll(nt,l=>{let i=l.replace(/{|}/g,"").split(".").filter(u=>!o.some(d=>Ae(u,d)));return`var(${no(n,Hn(i.join("-")))}${D(r)?`, ${r}`:""})`});return Ae(s.replace(to,"0"),eo)?`calc(${s})`:s}return a}else if(Go(e))return e}function yr(e,t,n){te(t,!1)&&e.push(`${t}:${n};`)}function Me(e,t){return e?`${e}{${t}}`:""}function ro(e,t){if(e.indexOf("dt(")===-1)return e;function n(s,l){let i=[],u=0,d="",c=null,p=0;for(;u<=s.length;){let m=s[u];if((m==='"'||m==="'"||m==="`")&&s[u-1]!=="\\"&&(c=c===m?null:m),!c&&(m==="("&&p++,m===")"&&p--,(m===","||u===s.length)&&p===0)){let b=d.trim();b.startsWith("dt(")?i.push(ro(b,l)):i.push(o(b)),d="",u++;continue}m!==void 0&&(d+=m),u++}return i}function o(s){let l=s[0];if((l==='"'||l==="'"||l==="`")&&s[s.length-1]===l)return s.slice(1,-1);let i=Number(s);return isNaN(i)?s:i}let r=[],a=[];for(let s=0;s<e.length;s++)if(e[s]==="d"&&e.slice(s,s+3)==="dt(")a.push(s),s+=2;else if(e[s]===")"&&a.length>0){let l=a.pop();a.length===0&&r.push([l,s])}if(!r.length)return e;for(let s=r.length-1;s>=0;s--){let[l,i]=r[s],u=e.slice(l+3,i),d=n(u,t),c=t(...d);e=e.slice(0,l)+c+e.slice(i+1)}return e}var vs=e=>{var t;let n=N.getTheme(),o=Zt(n,e,void 0,"variable"),r=(t=o?.match(/--[\w-]+/g))==null?void 0:t[0],a=Zt(n,e,void 0,"value");return{name:r,variable:o,value:a}},Le=(...e)=>Zt(N.getTheme(),...e),Zt=(e={},t,n,o)=>{if(t){let{variable:r,options:a}=N.defaults||{},{prefix:s,transform:l}=e?.options||a||{},i=Ae(t,nt)?t:`{${t}}`;return o==="value"||je(o)&&l==="strict"?N.getTokenValue(t):oo(i,void 0,s,[r.excludedKeyRegex],n)}return""};function yt(e,...t){if(e instanceof Array){let n=e.reduce((o,r,a)=>{var s;return o+r+((s=ae(t[a],{dt:Le}))!=null?s:"")},"");return ro(n,Le)}return ae(e,{dt:Le})}function _r(e,t={}){let n=N.defaults.variable,{prefix:o=n.prefix,selector:r=n.selector,excludedKeyRegex:a=n.excludedKeyRegex}=t,s=[],l=[],i=[{node:e,path:o}];for(;i.length;){let{node:d,path:c}=i.pop();for(let p in d){let m=d[p],b=vr(m),y=Ae(p,a)?Qt(c):Qt(c,Hn(p));if(_e(b))i.push({node:b,path:y});else{let g=no(y),_=oo(b,y,o,[a]);yr(l,g,_);let $=y;o&&$.startsWith(o+"-")&&($=$.slice(o.length+1)),s.push($.replace(/-/g,"."))}}}let u=l.join("");return{value:l,tokens:s,declarations:u,css:Me(r,u)}}var ce={regex:{rules:{class:{pattern:/^\.([a-zA-Z][\w-]*)$/,resolve(e){return{type:"class",selector:e,matched:this.pattern.test(e.trim())}}},attr:{pattern:/^\[(.*)\]$/,resolve(e){return{type:"attr",selector:`:root${e},:host${e}`,matched:this.pattern.test(e.trim())}}},media:{pattern:/^@media (.*)$/,resolve(e){return{type:"media",selector:e,matched:this.pattern.test(e.trim())}}},system:{pattern:/^system$/,resolve(e){return{type:"system",selector:"@media (prefers-color-scheme: dark)",matched:this.pattern.test(e.trim())}}},custom:{resolve(e){return{type:"custom",selector:e,matched:!0}}}},resolve(e){let t=Object.keys(this.rules).filter(n=>n!=="custom").map(n=>this.rules[n]);return[e].flat().map(n=>{var o;return(o=t.map(r=>r.resolve(n)).find(r=>r.matched))!=null?o:this.rules.custom.resolve(n)})}},_toVariables(e,t){return _r(e,{prefix:t?.prefix})},getCommon({name:e="",theme:t={},params:n,set:o,defaults:r}){var a,s,l,i,u,d,c;let{preset:p,options:m}=t,b,y,g,_,$,j,v;if(D(p)&&m.transform!=="strict"){let{primitive:k,semantic:B,extend:J}=p,me=B||{},{colorScheme:fe}=me,ne=we(me,["colorScheme"]),be=J||{},{colorScheme:ve}=be,ge=we(be,["colorScheme"]),ue=fe||{},{dark:de}=ue,ie=we(ue,["dark"]),oe=ve||{},{dark:se}=oe,le=we(oe,["dark"]),Y=D(k)?this._toVariables({primitive:k},m):{},U=D(ne)?this._toVariables({semantic:ne},m):{},Se=D(ie)?this._toVariables({light:ie},m):{},De=D(de)?this._toVariables({dark:de},m):{},$e=D(ge)?this._toVariables({semantic:ge},m):{},ft=D(le)?this._toVariables({light:le},m):{},bt=D(se)?this._toVariables({dark:se},m):{},[z,Et]=[(a=Y.declarations)!=null?a:"",Y.tokens],[At,Lt]=[(s=U.declarations)!=null?s:"",U.tokens||[]],[Nt,jt]=[(l=Se.declarations)!=null?l:"",Se.tokens||[]],[vt,Re]=[(i=De.declarations)!=null?i:"",De.tokens||[]],[It,Oe]=[(u=$e.declarations)!=null?u:"",$e.tokens||[]],[Dt,gt]=[(d=ft.declarations)!=null?d:"",ft.tokens||[]],[Rt,Mt]=[(c=bt.declarations)!=null?c:"",bt.tokens||[]];b=this.transformCSS(e,z,"light","variable",m,o,r),y=Et;let ke=this.transformCSS(e,`${At}${Nt}`,"light","variable",m,o,r),Te=this.transformCSS(e,`${vt}`,"dark","variable",m,o,r);g=`${ke}${Te}`,_=[...new Set([...Lt,...jt,...Re])];let re=this.transformCSS(e,`${It}${Dt}color-scheme:light`,"light","variable",m,o,r),qe=this.transformCSS(e,`${Rt}color-scheme:dark`,"dark","variable",m,o,r);$=`${re}${qe}`,j=[...new Set([...Oe,...gt,...Mt])],v=ae(p.css,{dt:Le})}return{primitive:{css:b,tokens:y},semantic:{css:g,tokens:_},global:{css:$,tokens:j},style:v}},getPreset({name:e="",preset:t={},options:n,params:o,set:r,defaults:a,selector:s}){var l,i,u;let d,c,p;if(D(t)&&n.transform!=="strict"){let m=e.replace("-directive",""),b=t,{colorScheme:y,extend:g,css:_}=b,$=we(b,["colorScheme","extend","css"]),j=g||{},{colorScheme:v}=j,k=we(j,["colorScheme"]),B=y||{},{dark:J}=B,me=we(B,["dark"]),fe=v||{},{dark:ne}=fe,be=we(fe,["dark"]),ve=D($)?this._toVariables({[m]:pe(pe({},$),k)},n):{},ge=D(me)?this._toVariables({[m]:pe(pe({},me),be)},n):{},ue=D(J)?this._toVariables({[m]:pe(pe({},J),ne)},n):{},[de,ie]=[(l=ve.declarations)!=null?l:"",ve.tokens||[]],[oe,se]=[(i=ge.declarations)!=null?i:"",ge.tokens||[]],[le,Y]=[(u=ue.declarations)!=null?u:"",ue.tokens||[]],U=this.transformCSS(m,`${de}${oe}`,"light","variable",n,r,a,s),Se=this.transformCSS(m,le,"dark","variable",n,r,a,s);d=`${U}${Se}`,c=[...new Set([...ie,...se,...Y])],p=ae(_,{dt:Le})}return{css:d,tokens:c,style:p}},getPresetC({name:e="",theme:t={},params:n,set:o,defaults:r}){var a;let{preset:s,options:l}=t,i=(a=s?.components)==null?void 0:a[e];return this.getPreset({name:e,preset:i,options:l,params:n,set:o,defaults:r})},getPresetD({name:e="",theme:t={},params:n,set:o,defaults:r}){var a,s;let l=e.replace("-directive",""),{preset:i,options:u}=t,d=((a=i?.components)==null?void 0:a[l])||((s=i?.directives)==null?void 0:s[l]);return this.getPreset({name:l,preset:d,options:u,params:n,set:o,defaults:r})},applyDarkColorScheme(e){return!(e.darkModeSelector==="none"||e.darkModeSelector===!1)},getColorSchemeOption(e,t){var n;return this.applyDarkColorScheme(e)?this.regex.resolve(e.darkModeSelector===!0?t.options.darkModeSelector:(n=e.darkModeSelector)!=null?n:t.options.darkModeSelector):[]},getLayerOrder(e,t={},n,o){let{cssLayer:r}=t;return r?`@layer ${ae(r.order||r.name||"primeui",n)}`:""},getCommonStyleSheet({name:e="",theme:t={},params:n,props:o={},set:r,defaults:a}){let s=this.getCommon({name:e,theme:t,params:n,set:r,defaults:a}),l=Object.entries(o).reduce((i,[u,d])=>i.push(`${u}="${d}"`)&&i,[]).join(" ");return Object.entries(s||{}).reduce((i,[u,d])=>{if(_e(d)&&Object.hasOwn(d,"css")){let c=Ze(d.css),p=`${u}-variables`;i.push(`<style type="text/css" data-primevue-style-id="${p}" ${l}>${c}</style>`)}return i},[]).join("")},getStyleSheet({name:e="",theme:t={},params:n,props:o={},set:r,defaults:a}){var s;let l={name:e,theme:t,params:n,set:r,defaults:a},i=(s=e.includes("-directive")?this.getPresetD(l):this.getPresetC(l))==null?void 0:s.css,u=Object.entries(o).reduce((d,[c,p])=>d.push(`${c}="${p}"`)&&d,[]).join(" ");return i?`<style type="text/css" data-primevue-style-id="${e}-variables" ${u}>${Ze(i)}</style>`:""},createTokens(e={},t,n="",o="",r={}){let a=function(l,i={},u=[]){if(u.includes(this.path))return console.warn(`Circular reference detected at ${this.path}`),{colorScheme:l,path:this.path,paths:i,value:void 0};u.push(this.path),i.name=this.path,i.binding||(i.binding={});let d=this.value;if(typeof this.value=="string"&&nt.test(this.value)){let c=this.value.trim().replace(nt,p=>{var m;let b=p.slice(1,-1),y=this.tokens[b];if(!y)return console.warn(`Token not found for path: ${b}`),"__UNRESOLVED__";let g=y.computed(l,i,u);return Array.isArray(g)&&g.length===2?`light-dark(${g[0].value},${g[1].value})`:(m=g?.value)!=null?m:"__UNRESOLVED__"});d=eo.test(c.replace(to,"0"))?`calc(${c})`:c}return je(i.binding)&&delete i.binding,u.pop(),{colorScheme:l,path:this.path,paths:i,value:d.includes("__UNRESOLVED__")?void 0:d}},s=(l,i,u)=>{Object.entries(l).forEach(([d,c])=>{let p=Ae(d,t.variable.excludedKeyRegex)?i:i?`${i}.${hn(d)}`:hn(d),m=u?`${u}.${d}`:d;_e(c)?s(c,p,m):(r[p]||(r[p]={paths:[],computed:(b,y={},g=[])=>{if(r[p].paths.length===1)return r[p].paths[0].computed(r[p].paths[0].scheme,y.binding,g);if(b&&b!=="none")for(let _=0;_<r[p].paths.length;_++){let $=r[p].paths[_];if($.scheme===b)return $.computed(b,y.binding,g)}return r[p].paths.map(_=>_.computed(_.scheme,y[_.scheme],g))}}),r[p].paths.push({path:m,value:c,scheme:m.includes("colorScheme.light")?"light":m.includes("colorScheme.dark")?"dark":"none",computed:a,tokens:r}))})};return s(e,n,o),r},getTokenValue(e,t,n){var o;let r=(l=>l.split(".").filter(i=>!Ae(i.toLowerCase(),n.variable.excludedKeyRegex)).join("."))(t),a=t.includes("colorScheme.light")?"light":t.includes("colorScheme.dark")?"dark":void 0,s=[(o=e[r])==null?void 0:o.computed(a)].flat().filter(l=>l);return s.length===1?s[0].value:s.reduce((l={},i)=>{let u=i,{colorScheme:d}=u,c=we(u,["colorScheme"]);return l[d]=c,l},void 0)},getSelectorRule(e,t,n,o){return n==="class"||n==="attr"?Me(D(t)?`${e}${t},${e} ${t}`:e,o):Me(e,Me(t??":root,:host",o))},transformCSS(e,t,n,o,r={},a,s,l){if(D(t)){let{cssLayer:i}=r;if(o!=="style"){let u=this.getColorSchemeOption(r,s);t=n==="dark"?u.reduce((d,{type:c,selector:p})=>(D(p)&&(d+=p.includes("[CSS]")?p.replace("[CSS]",t):this.getSelectorRule(p,l,c,t)),d),""):Me(l??":root,:host",t)}if(i){let u={name:"primeui"};_e(i)&&(u.name=ae(i.name,{name:e,type:o})),D(u.name)&&(t=Me(`@layer ${u.name}`,t),a?.layerNames(u.name))}return t}return""}},N={defaults:{variable:{prefix:"p",selector:":root,:host",excludedKeyRegex:/^(primitive|semantic|components|directives|variables|colorscheme|light|dark|common|root|states|extend|css)$/gi},options:{prefix:"p",darkModeSelector:"system",cssLayer:!1}},_theme:void 0,_layerNames:new Set,_loadedStyleNames:new Set,_loadingStyles:new Set,_tokens:{},update(e={}){let{theme:t}=e;t&&(this._theme=Bt(pe({},t),{options:pe(pe({},this.defaults.options),t.options)}),this._tokens=ce.createTokens(this.preset,this.defaults),this.clearLoadedStyleNames())},get theme(){return this._theme},get preset(){var e;return((e=this.theme)==null?void 0:e.preset)||{}},get options(){var e;return((e=this.theme)==null?void 0:e.options)||{}},get tokens(){return this._tokens},getTheme(){return this.theme},setTheme(e){this.update({theme:e}),q.emit("theme:change",e)},getPreset(){return this.preset},setPreset(e){this._theme=Bt(pe({},this.theme),{preset:e}),this._tokens=ce.createTokens(e,this.defaults),this.clearLoadedStyleNames(),q.emit("preset:change",e),q.emit("theme:change",this.theme)},getOptions(){return this.options},setOptions(e){this._theme=Bt(pe({},this.theme),{options:e}),this.clearLoadedStyleNames(),q.emit("options:change",e),q.emit("theme:change",this.theme)},getLayerNames(){return[...this._layerNames]},setLayerNames(e){this._layerNames.add(e)},getLoadedStyleNames(){return this._loadedStyleNames},isStyleNameLoaded(e){return this._loadedStyleNames.has(e)},setLoadedStyleName(e){this._loadedStyleNames.add(e)},deleteLoadedStyleName(e){this._loadedStyleNames.delete(e)},clearLoadedStyleNames(){this._loadedStyleNames.clear()},getTokenValue(e){return ce.getTokenValue(this.tokens,e,this.defaults)},getCommon(e="",t){return ce.getCommon({name:e,theme:this.theme,params:t,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}})},getComponent(e="",t){let n={name:e,theme:this.theme,params:t,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}};return ce.getPresetC(n)},getDirective(e="",t){let n={name:e,theme:this.theme,params:t,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}};return ce.getPresetD(n)},getCustomPreset(e="",t,n,o){let r={name:e,preset:t,options:this.options,selector:n,params:o,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}};return ce.getPreset(r)},getLayerOrderCSS(e=""){return ce.getLayerOrder(e,this.options,{names:this.getLayerNames()},this.defaults)},transformCSS(e="",t,n="style",o){return ce.transformCSS(e,t,o,n,this.options,{layerNames:this.setLayerNames.bind(this)},this.defaults)},getCommonStyleSheet(e="",t,n={}){return ce.getCommonStyleSheet({name:e,theme:this.theme,params:t,props:n,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}})},getStyleSheet(e,t,n={}){return ce.getStyleSheet({name:e,theme:this.theme,params:t,props:n,defaults:this.defaults,set:{layerNames:this.setLayerNames.bind(this)}})},onStyleMounted(e){this._loadingStyles.add(e)},onStyleUpdated(e){this._loadingStyles.add(e)},onStyleLoaded(e,{name:t}){this._loadingStyles.size&&(this._loadingStyles.delete(t),q.emit(`theme:${t}:load`,e),!this._loadingStyles.size&&q.emit("theme:load"))}},F={STARTS_WITH:"startsWith",CONTAINS:"contains",NOT_CONTAINS:"notContains",ENDS_WITH:"endsWith",EQUALS:"equals",NOT_EQUALS:"notEquals",LESS_THAN:"lt",LESS_THAN_OR_EQUAL_TO:"lte",GREATER_THAN:"gt",GREATER_THAN_OR_EQUAL_TO:"gte",DATE_IS:"dateIs",DATE_IS_NOT:"dateIsNot",DATE_BEFORE:"dateBefore",DATE_AFTER:"dateAfter"},Sr=`
    *,
    ::before,
    ::after {
        box-sizing: border-box;
    }

    .p-collapsible-enter-active {
        animation: p-animate-collapsible-expand 0.2s ease-out;
        overflow: hidden;
    }

    .p-collapsible-leave-active {
        animation: p-animate-collapsible-collapse 0.2s ease-out;
        overflow: hidden;
    }

    @keyframes p-animate-collapsible-expand {
        from {
            grid-template-rows: 0fr;
        }
        to {
            grid-template-rows: 1fr;
        }
    }

    @keyframes p-animate-collapsible-collapse {
        from {
            grid-template-rows: 1fr;
        }
        to {
            grid-template-rows: 0fr;
        }
    }

    .p-disabled,
    .p-disabled * {
        cursor: default;
        pointer-events: none;
        user-select: none;
    }

    .p-disabled,
    .p-component:disabled {
        opacity: dt('disabled.opacity');
    }

    .pi {
        font-size: dt('icon.size');
    }

    .p-icon {
        width: dt('icon.size');
        height: dt('icon.size');
    }

    .p-overlay-mask {
        background: var(--px-mask-background, dt('mask.background'));
        color: dt('mask.color');
        position: fixed;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
    }

    .p-overlay-mask-enter-active {
        animation: p-animate-overlay-mask-enter dt('mask.transition.duration') forwards;
    }

    .p-overlay-mask-leave-active {
        animation: p-animate-overlay-mask-leave dt('mask.transition.duration') forwards;
    }

    @keyframes p-animate-overlay-mask-enter {
        from {
            background: transparent;
        }
        to {
            background: var(--px-mask-background, dt('mask.background'));
        }
    }
    @keyframes p-animate-overlay-mask-leave {
        from {
            background: var(--px-mask-background, dt('mask.background'));
        }
        to {
            background: transparent;
        }
    }

    .p-anchored-overlay-enter-active {
        animation: p-animate-anchored-overlay-enter 300ms cubic-bezier(.19,1,.22,1);
    }

    .p-anchored-overlay-leave-active {
        animation: p-animate-anchored-overlay-leave 300ms cubic-bezier(.19,1,.22,1);
    }

    @keyframes p-animate-anchored-overlay-enter {
        from {
            opacity: 0;
            transform: scale(0.93);
        }
    }

    @keyframes p-animate-anchored-overlay-leave {
        to {
            opacity: 0;
            transform: scale(0.93);
        }
    }
`;function ot(e){"@babel/helpers - typeof";return ot=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},ot(e)}function yn(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function _n(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?yn(Object(n),!0).forEach(function(o){wr(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):yn(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function wr(e,t,n){return(t=$r(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function $r(e){var t=kr(e,"string");return ot(t)=="symbol"?t:t+""}function kr(e,t){if(ot(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(ot(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}function Pr(e){var t=arguments.length>1&&arguments[1]!==void 0?arguments[1]:!0;dn()&&dn().components?Bn(e):t?e():xo(e)}var xr=0;function Or(e){var t=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},n=R(!1),o=R(e),r=R(null),a=ur()?window.document:void 0,s=t.document,l=s===void 0?a:s,i=t.immediate,u=i===void 0?!0:i,d=t.manual,c=d===void 0?!1:d,p=t.name,m=p===void 0?"style_".concat(++xr):p,b=t.id,y=b===void 0?void 0:b,g=t.media,_=g===void 0?void 0:g,$=t.nonce,j=$===void 0?void 0:$,v=t.first,k=v===void 0?!1:v,B=t.onMounted,J=B===void 0?void 0:B,me=t.onUpdated,fe=me===void 0?void 0:me,ne=t.onLoad,be=ne===void 0?void 0:ne,ve=t.props,ge=ve===void 0?{}:ve,ue=function(){},de=function(se){var le=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};if(l){var Y=_n(_n({},ge),le),U=Y.name||m,Se=Y.id||y,De=Y.nonce||j;r.value=l.querySelector('style[data-primevue-style-id="'.concat(U,'"]'))||l.getElementById(Se)||l.createElement("style"),r.value.isConnected||(o.value=se||e,Pt(r.value,{type:"text/css",id:Se,media:_,nonce:De}),k?l.head.prepend(r.value):l.head.appendChild(r.value),dr(r.value,"data-primevue-style-id",U),Pt(r.value,Y),r.value.onload=function($e){return be?.($e,{name:U})},J?.(U)),!n.value&&(ue=Ve(o,function($e){r.value.textContent=$e,fe?.(U)},{immediate:!0}),n.value=!0)}},ie=function(){!l||!n.value||(ue(),or(r.value)&&l.head.removeChild(r.value),n.value=!1,r.value=null)};return u&&!c&&Pr(de),{id:y,name:m,el:r,css:o,unload:ie,load:de,isLoaded:Po(n)}}function rt(e){"@babel/helpers - typeof";return rt=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},rt(e)}var Sn,wn,$n,kn;function Pn(e,t){return Ar(e)||Er(e,t)||Cr(e,t)||Tr()}function Tr(){throw new TypeError(`Invalid attempt to destructure non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function Cr(e,t){if(e){if(typeof e=="string")return xn(e,t);var n={}.toString.call(e).slice(8,-1);return n==="Object"&&e.constructor&&(n=e.constructor.name),n==="Map"||n==="Set"?Array.from(e):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?xn(e,t):void 0}}function xn(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,o=Array(t);n<t;n++)o[n]=e[n];return o}function Er(e,t){var n=e==null?null:typeof Symbol<"u"&&e[Symbol.iterator]||e["@@iterator"];if(n!=null){var o,r,a,s,l=[],i=!0,u=!1;try{if(a=(n=n.call(e)).next,t!==0)for(;!(i=(o=a.call(n)).done)&&(l.push(o.value),l.length!==t);i=!0);}catch(d){u=!0,r=d}finally{try{if(!i&&n.return!=null&&(s=n.return(),Object(s)!==s))return}finally{if(u)throw r}}return l}}function Ar(e){if(Array.isArray(e))return e}function On(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function Wt(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?On(Object(n),!0).forEach(function(o){Lr(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):On(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function Lr(e,t,n){return(t=Nr(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Nr(e){var t=jr(e,"string");return rt(t)=="symbol"?t:t+""}function jr(e,t){if(rt(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(rt(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}function _t(e,t){return t||(t=e.slice(0)),Object.freeze(Object.defineProperties(e,{raw:{value:Object.freeze(t)}}))}var Ir=function(t){var n=t.dt;return`
.p-hidden-accessible {
    border: 0;
    clip: rect(0 0 0 0);
    height: 1px;
    margin: -1px;
    opacity: 0;
    overflow: hidden;
    padding: 0;
    pointer-events: none;
    position: absolute;
    white-space: nowrap;
    width: 1px;
}

.p-overflow-hidden {
    overflow: hidden;
    padding-right: `.concat(n("scrollbar.width"),`;
}
`)},Dr={},Rr={},M={name:"base",css:Ir,style:Sr,classes:Dr,inlineStyles:Rr,load:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},o=arguments.length>2&&arguments[2]!==void 0?arguments[2]:function(a){return a},r=o(yt(Sn||(Sn=_t(["",""])),t));return D(r)?Or(Ze(r),Wt({name:this.name},n)):{}},loadCSS:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{};return this.load(this.css,t)},loadStyle:function(){var t=this,n=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},o=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"";return this.load(this.style,n,function(){var r=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"";return N.transformCSS(n.name||t.name,"".concat(r).concat(yt(wn||(wn=_t(["",""])),o)))})},getCommonTheme:function(t){return N.getCommon(this.name,t)},getComponentTheme:function(t){return N.getComponent(this.name,t)},getDirectiveTheme:function(t){return N.getDirective(this.name,t)},getPresetTheme:function(t,n,o){return N.getCustomPreset(this.name,t,n,o)},getLayerOrderThemeCSS:function(){return N.getLayerOrderCSS(this.name)},getStyleSheet:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};if(this.css){var o=ae(this.css,{dt:Le})||"",r=Ze(yt($n||($n=_t(["","",""])),o,t)),a=Object.entries(n).reduce(function(s,l){var i=Pn(l,2),u=i[0],d=i[1];return s.push("".concat(u,'="').concat(d,'"'))&&s},[]).join(" ");return D(r)?'<style type="text/css" data-primevue-style-id="'.concat(this.name,'" ').concat(a,">").concat(r,"</style>"):""}return""},getCommonThemeStyleSheet:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};return N.getCommonStyleSheet(this.name,t,n)},getThemeStyleSheet:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},o=[N.getStyleSheet(this.name,t,n)];if(this.style){var r=this.name==="base"?"global-style":"".concat(this.name,"-style"),a=yt(kn||(kn=_t(["",""])),ae(this.style,{dt:Le})),s=Ze(N.transformCSS(r,a)),l=Object.entries(n).reduce(function(i,u){var d=Pn(u,2),c=d[0],p=d[1];return i.push("".concat(c,'="').concat(p,'"'))&&i},[]).join(" ");D(s)&&o.push('<style type="text/css" data-primevue-style-id="'.concat(r,'" ').concat(l,">").concat(s,"</style>"))}return o.join("")},extend:function(t){return Wt(Wt({},this),{},{css:void 0,style:void 0},t)}},xe=qn();function at(e){"@babel/helpers - typeof";return at=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},at(e)}function Tn(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function St(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?Tn(Object(n),!0).forEach(function(o){Mr(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):Tn(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function Mr(e,t,n){return(t=Vr(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Vr(e){var t=Br(e,"string");return at(t)=="symbol"?t:t+""}function Br(e,t){if(at(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(at(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var Wr={ripple:!1,inputStyle:null,inputVariant:null,locale:{startsWith:"Starts with",contains:"Contains",notContains:"Not contains",endsWith:"Ends with",equals:"Equals",notEquals:"Not equals",noFilter:"No Filter",lt:"Less than",lte:"Less than or equal to",gt:"Greater than",gte:"Greater than or equal to",dateIs:"Date is",dateIsNot:"Date is not",dateBefore:"Date is before",dateAfter:"Date is after",clear:"Clear",apply:"Apply",matchAll:"Match All",matchAny:"Match Any",addRule:"Add Rule",removeRule:"Remove Rule",accept:"Yes",reject:"No",choose:"Choose",upload:"Upload",cancel:"Cancel",completed:"Completed",pending:"Pending",fileSizeTypes:["B","KB","MB","GB","TB","PB","EB","ZB","YB"],dayNames:["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"],dayNamesShort:["Sun","Mon","Tue","Wed","Thu","Fri","Sat"],dayNamesMin:["Su","Mo","Tu","We","Th","Fr","Sa"],monthNames:["January","February","March","April","May","June","July","August","September","October","November","December"],monthNamesShort:["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],chooseYear:"Choose Year",chooseMonth:"Choose Month",chooseDate:"Choose Date",prevDecade:"Previous Decade",nextDecade:"Next Decade",prevYear:"Previous Year",nextYear:"Next Year",prevMonth:"Previous Month",nextMonth:"Next Month",prevHour:"Previous Hour",nextHour:"Next Hour",prevMinute:"Previous Minute",nextMinute:"Next Minute",prevSecond:"Previous Second",nextSecond:"Next Second",am:"am",pm:"pm",today:"Today",weekHeader:"Wk",firstDayOfWeek:0,showMonthAfterYear:!1,dateFormat:"mm/dd/yy",weak:"Weak",medium:"Medium",strong:"Strong",passwordPrompt:"Enter a password",emptyFilterMessage:"No results found",searchMessage:"{0} results are available",selectionMessage:"{0} items selected",emptySelectionMessage:"No selected item",emptySearchMessage:"No results found",fileChosenMessage:"{0} files",noFileChosenMessage:"No file chosen",emptyMessage:"No available options",aria:{trueLabel:"True",falseLabel:"False",nullLabel:"Not Selected",star:"1 star",stars:"{star} stars",selectAll:"All items selected",unselectAll:"All items unselected",close:"Close",previous:"Previous",next:"Next",navigation:"Navigation",scrollTop:"Scroll Top",moveTop:"Move Top",moveUp:"Move Up",moveDown:"Move Down",moveBottom:"Move Bottom",moveToTarget:"Move to Target",moveToSource:"Move to Source",moveAllToTarget:"Move All to Target",moveAllToSource:"Move All to Source",pageLabel:"Page {page}",firstPageLabel:"First Page",lastPageLabel:"Last Page",nextPageLabel:"Next Page",prevPageLabel:"Previous Page",rowsPerPageLabel:"Rows per page",jumpToPageDropdownLabel:"Jump to Page Dropdown",jumpToPageInputLabel:"Jump to Page Input",selectRow:"Row Selected",unselectRow:"Row Unselected",expandRow:"Row Expanded",collapseRow:"Row Collapsed",showFilterMenu:"Show Filter Menu",hideFilterMenu:"Hide Filter Menu",filterOperator:"Filter Operator",filterConstraint:"Filter Constraint",editRow:"Row Edit",saveEdit:"Save Edit",cancelEdit:"Cancel Edit",listView:"List View",gridView:"Grid View",slide:"Slide",slideNumber:"{slideNumber}",zoomImage:"Zoom Image",zoomIn:"Zoom In",zoomOut:"Zoom Out",rotateRight:"Rotate Right",rotateLeft:"Rotate Left",listLabel:"Option List"}},filterMatchModeOptions:{text:[F.STARTS_WITH,F.CONTAINS,F.NOT_CONTAINS,F.ENDS_WITH,F.EQUALS,F.NOT_EQUALS],numeric:[F.EQUALS,F.NOT_EQUALS,F.LESS_THAN,F.LESS_THAN_OR_EQUAL_TO,F.GREATER_THAN,F.GREATER_THAN_OR_EQUAL_TO],date:[F.DATE_IS,F.DATE_IS_NOT,F.DATE_BEFORE,F.DATE_AFTER]},zIndex:{modal:1100,overlay:1e3,menu:1e3,tooltip:1100},theme:void 0,unstyled:!1,pt:void 0,ptOptions:{mergeSections:!0,mergeProps:!1},csp:{nonce:void 0}},Ur=Symbol();function zr(e,t){var n={config:Oo(t)};return e.config.globalProperties.$primevue=n,e.provide(Ur,n),Hr(),qr(e,n),n}var Be=[];function Hr(){q.clear(),Be.forEach(function(e){return e?.()}),Be=[]}function qr(e,t){var n=R(!1),o=function(){var u;if(((u=t.config)===null||u===void 0?void 0:u.theme)!=="none"&&!N.isStyleNameLoaded("common")){var d,c,p=((d=M.getCommonTheme)===null||d===void 0?void 0:d.call(M))||{},m=p.primitive,b=p.semantic,y=p.global,g=p.style,_={nonce:(c=t.config)===null||c===void 0||(c=c.csp)===null||c===void 0?void 0:c.nonce};M.load(m?.css,St({name:"primitive-variables"},_)),M.load(b?.css,St({name:"semantic-variables"},_)),M.load(y?.css,St({name:"global-variables"},_)),M.loadStyle(St({name:"global-style"},_),g),N.setLoadedStyleName("common")}};q.on("theme:change",function(i){n.value||(e.config.globalProperties.$primevue.config.theme=i,n.value=!0)});var r=Ve(t.config,function(i,u){xe.emit("config:change",{newValue:i,oldValue:u})},{immediate:!0,deep:!0}),a=Ve(function(){return t.config.ripple},function(i,u){xe.emit("config:ripple:change",{newValue:i,oldValue:u})},{immediate:!0,deep:!0}),s=Ve(function(){return t.config.theme},function(i,u){n.value||N.setTheme(i),t.config.unstyled||o(),n.value=!1,xe.emit("config:theme:change",{newValue:i,oldValue:u})},{immediate:!0,deep:!1}),l=Ve(function(){return t.config.unstyled},function(i,u){!i&&t.config.theme&&o(),xe.emit("config:unstyled:change",{newValue:i,oldValue:u})},{immediate:!0,deep:!0});Be.push(r),Be.push(a),Be.push(s),Be.push(l)}var Kr={install:function(t,n){var o=Yo(Wr,n);zr(t,o)}};const Fr={install:e=>e.use(Kr,{theme:"none"})};var Pe={_loadedStyleNames:new Set,getLoadedStyleNames:function(){return this._loadedStyleNames},isStyleNameLoaded:function(t){return this._loadedStyleNames.has(t)},setLoadedStyleName:function(t){this._loadedStyleNames.add(t)},deleteLoadedStyleName:function(t){this._loadedStyleNames.delete(t)},clearLoadedStyleNames:function(){this._loadedStyleNames.clear()}};function Gr(){var e=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"pc",t=To();return"".concat(e).concat(t.replace("v-","").replaceAll("-","_"))}var Cn=M.extend({name:"common"});function it(e){"@babel/helpers - typeof";return it=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},it(e)}function Yr(e){return so(e)||Qr(e)||io(e)||ao()}function Qr(e){if(typeof Symbol<"u"&&e[Symbol.iterator]!=null||e["@@iterator"]!=null)return Array.from(e)}function Ke(e,t){return so(e)||Zr(e,t)||io(e,t)||ao()}function ao(){throw new TypeError(`Invalid attempt to destructure non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function io(e,t){if(e){if(typeof e=="string")return Jt(e,t);var n={}.toString.call(e).slice(8,-1);return n==="Object"&&e.constructor&&(n=e.constructor.name),n==="Map"||n==="Set"?Array.from(e):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?Jt(e,t):void 0}}function Jt(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,o=Array(t);n<t;n++)o[n]=e[n];return o}function Zr(e,t){var n=e==null?null:typeof Symbol<"u"&&e[Symbol.iterator]||e["@@iterator"];if(n!=null){var o,r,a,s,l=[],i=!0,u=!1;try{if(a=(n=n.call(e)).next,t===0){if(Object(n)!==n)return;i=!1}else for(;!(i=(o=a.call(n)).done)&&(l.push(o.value),l.length!==t);i=!0);}catch(d){u=!0,r=d}finally{try{if(!i&&n.return!=null&&(s=n.return(),Object(s)!==s))return}finally{if(u)throw r}}return l}}function so(e){if(Array.isArray(e))return e}function En(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function O(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?En(Object(n),!0).forEach(function(o){Qe(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):En(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function Qe(e,t,n){return(t=Jr(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Jr(e){var t=Xr(e,"string");return it(t)=="symbol"?t:t+""}function Xr(e,t){if(it(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(it(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var on={name:"BaseComponent",props:{pt:{type:Object,default:void 0},ptOptions:{type:Object,default:void 0},unstyled:{type:Boolean,default:void 0},dt:{type:Object,default:void 0}},inject:{$parentInstance:{default:void 0}},watch:{isUnstyled:{immediate:!0,handler:function(t){q.off("theme:change",this._loadCoreStyles),t||(this._loadCoreStyles(),this._themeChangeListener(this._loadCoreStyles))}},dt:{immediate:!0,handler:function(t,n){var o=this;q.off("theme:change",this._themeScopedListener),t?(this._loadScopedThemeStyles(t),this._themeScopedListener=function(){return o._loadScopedThemeStyles(t)},this._themeChangeListener(this._themeScopedListener)):this._unloadScopedThemeStyles()}}},scopedStyleEl:void 0,rootEl:void 0,uid:void 0,$attrSelector:void 0,beforeCreate:function(){var t,n,o,r,a,s,l,i,u,d,c,p=(t=this.pt)===null||t===void 0?void 0:t._usept,m=p?(n=this.pt)===null||n===void 0||(n=n.originalValue)===null||n===void 0?void 0:n[this.$.type.name]:void 0,b=p?(o=this.pt)===null||o===void 0||(o=o.value)===null||o===void 0?void 0:o[this.$.type.name]:this.pt;(r=b||m)===null||r===void 0||(r=r.hooks)===null||r===void 0||(a=r.onBeforeCreate)===null||a===void 0||a.call(r);var y=(s=this.$primevueConfig)===null||s===void 0||(s=s.pt)===null||s===void 0?void 0:s._usept,g=y?(l=this.$primevue)===null||l===void 0||(l=l.config)===null||l===void 0||(l=l.pt)===null||l===void 0?void 0:l.originalValue:void 0,_=y?(i=this.$primevue)===null||i===void 0||(i=i.config)===null||i===void 0||(i=i.pt)===null||i===void 0?void 0:i.value:(u=this.$primevue)===null||u===void 0||(u=u.config)===null||u===void 0?void 0:u.pt;(d=_||g)===null||d===void 0||(d=d[this.$.type.name])===null||d===void 0||(d=d.hooks)===null||d===void 0||(c=d.onBeforeCreate)===null||c===void 0||c.call(d),this.$attrSelector=Gr(),this.uid=this.$attrs.id||this.$attrSelector.replace("pc","pv_id_")},created:function(){this._hook("onCreated")},beforeMount:function(){var t;this.rootEl=Yn(Ie(this.$el)?this.$el:(t=this.$el)===null||t===void 0?void 0:t.parentElement,"[".concat(this.$attrSelector,"]")),this.rootEl&&(this.rootEl.$pc=O({name:this.$.type.name,attrSelector:this.$attrSelector},this.$params)),this._loadStyles(),this._hook("onBeforeMount")},mounted:function(){this._hook("onMounted")},beforeUpdate:function(){this._hook("onBeforeUpdate")},updated:function(){this._hook("onUpdated")},beforeUnmount:function(){this._hook("onBeforeUnmount")},unmounted:function(){this._removeThemeListeners(),this._unloadScopedThemeStyles(),this._hook("onUnmounted")},methods:{_hook:function(t){if(!this.$options.hostName){var n=this._usePT(this._getPT(this.pt,this.$.type.name),this._getOptionValue,"hooks.".concat(t)),o=this._useDefaultPT(this._getOptionValue,"hooks.".concat(t));n?.(),o?.()}},_mergeProps:function(t){for(var n=arguments.length,o=new Array(n>1?n-1:0),r=1;r<n;r++)o[r-1]=arguments[r];return Tt(t)?t.apply(void 0,o):ee.apply(void 0,o)},_load:function(){Pe.isStyleNameLoaded("base")||(M.loadCSS(this.$styleOptions),this._loadGlobalStyles(),Pe.setLoadedStyleName("base")),this._loadThemeStyles()},_loadStyles:function(){this._load(),this._themeChangeListener(this._load)},_loadCoreStyles:function(){var t,n;!Pe.isStyleNameLoaded((t=this.$style)===null||t===void 0?void 0:t.name)&&(n=this.$style)!==null&&n!==void 0&&n.name&&(Cn.loadCSS(this.$styleOptions),this.$options.style&&this.$style.loadCSS(this.$styleOptions),Pe.setLoadedStyleName(this.$style.name))},_loadGlobalStyles:function(){var t=this._useGlobalPT(this._getOptionValue,"global.css",this.$params);D(t)&&M.load(t,O({name:"global"},this.$styleOptions))},_loadThemeStyles:function(){var t,n;if(!(this.isUnstyled||this.$theme==="none")){if(!N.isStyleNameLoaded("common")){var o,r,a=((o=this.$style)===null||o===void 0||(r=o.getCommonTheme)===null||r===void 0?void 0:r.call(o))||{},s=a.primitive,l=a.semantic,i=a.global,u=a.style;M.load(s?.css,O({name:"primitive-variables"},this.$styleOptions)),M.load(l?.css,O({name:"semantic-variables"},this.$styleOptions)),M.load(i?.css,O({name:"global-variables"},this.$styleOptions)),M.loadStyle(O({name:"global-style"},this.$styleOptions),u),N.setLoadedStyleName("common")}if(!N.isStyleNameLoaded((t=this.$style)===null||t===void 0?void 0:t.name)&&(n=this.$style)!==null&&n!==void 0&&n.name){var d,c,p,m,b=((d=this.$style)===null||d===void 0||(c=d.getComponentTheme)===null||c===void 0?void 0:c.call(d))||{},y=b.css,g=b.style;(p=this.$style)===null||p===void 0||p.load(y,O({name:"".concat(this.$style.name,"-variables")},this.$styleOptions)),(m=this.$style)===null||m===void 0||m.loadStyle(O({name:"".concat(this.$style.name,"-style")},this.$styleOptions),g),N.setLoadedStyleName(this.$style.name)}if(!N.isStyleNameLoaded("layer-order")){var _,$,j=(_=this.$style)===null||_===void 0||($=_.getLayerOrderThemeCSS)===null||$===void 0?void 0:$.call(_);M.load(j,O({name:"layer-order",first:!0},this.$styleOptions)),N.setLoadedStyleName("layer-order")}}},_loadScopedThemeStyles:function(t){var n,o,r,a=((n=this.$style)===null||n===void 0||(o=n.getPresetTheme)===null||o===void 0?void 0:o.call(n,t,"[".concat(this.$attrSelector,"]")))||{},s=a.css,l=(r=this.$style)===null||r===void 0?void 0:r.load(s,O({name:"".concat(this.$attrSelector,"-").concat(this.$style.name)},this.$styleOptions));this.scopedStyleEl=l.el},_unloadScopedThemeStyles:function(){var t;(t=this.scopedStyleEl)===null||t===void 0||(t=t.value)===null||t===void 0||t.remove()},_themeChangeListener:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:function(){};Pe.clearLoadedStyleNames(),q.on("theme:change",t)},_removeThemeListeners:function(){q.off("theme:change",this._loadCoreStyles),q.off("theme:change",this._load),q.off("theme:change",this._themeScopedListener)},_getHostInstance:function(t){return t?this.$options.hostName?t.$.type.name===this.$options.hostName?t:this._getHostInstance(t.$parentInstance):t.$parentInstance:void 0},_getPropValue:function(t){var n;return this[t]||((n=this._getHostInstance(this))===null||n===void 0?void 0:n[t])},_getOptionValue:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",o=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{};return nn(t,n,o)},_getPTValue:function(){var t,n=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},o=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",r=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{},a=arguments.length>3&&arguments[3]!==void 0?arguments[3]:!0,s=/./g.test(o)&&!!r[o.split(".")[0]],l=this._getPropValue("ptOptions")||((t=this.$primevueConfig)===null||t===void 0?void 0:t.ptOptions)||{},i=l.mergeSections,u=i===void 0?!0:i,d=l.mergeProps,c=d===void 0?!1:d,p=a?s?this._useGlobalPT(this._getPTClassValue,o,r):this._useDefaultPT(this._getPTClassValue,o,r):void 0,m=s?void 0:this._getPTSelf(n,this._getPTClassValue,o,O(O({},r),{},{global:p||{}})),b=this._getPTDatasets(o);return u||!u&&m?c?this._mergeProps(c,p,m,b):O(O(O({},p),m),b):O(O({},m),b)},_getPTSelf:function(){for(var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length,o=new Array(n>1?n-1:0),r=1;r<n;r++)o[r-1]=arguments[r];return ee(this._usePT.apply(this,[this._getPT(t,this.$name)].concat(o)),this._usePT.apply(this,[this.$_attrsPT].concat(o)))},_getPTDatasets:function(){var t,n,o=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",r="data-pc-",a=o==="root"&&D((t=this.pt)===null||t===void 0?void 0:t["data-pc-section"]);return o!=="transition"&&O(O({},o==="root"&&O(O(Qe({},"".concat(r,"name"),ye(a?(n=this.pt)===null||n===void 0?void 0:n["data-pc-section"]:this.$.type.name)),a&&Qe({},"".concat(r,"extend"),ye(this.$.type.name))),{},Qe({},"".concat(this.$attrSelector),""))),{},Qe({},"".concat(r,"section"),ye(o)))},_getPTClassValue:function(){var t=this._getOptionValue.apply(this,arguments);return te(t)||zn(t)?{class:t}:t},_getPT:function(t){var n=this,o=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",r=arguments.length>2?arguments[2]:void 0,a=function(l){var i,u=arguments.length>1&&arguments[1]!==void 0?arguments[1]:!1,d=r?r(l):l,c=ye(o),p=ye(n.$name);return(i=u?c!==p?d?.[c]:void 0:d?.[c])!==null&&i!==void 0?i:d};return t!=null&&t.hasOwnProperty("_usept")?{_usept:t._usept,originalValue:a(t.originalValue),value:a(t.value)}:a(t,!0)},_usePT:function(t,n,o,r){var a=function(y){return n(y,o,r)};if(t!=null&&t.hasOwnProperty("_usept")){var s,l=t._usept||((s=this.$primevueConfig)===null||s===void 0?void 0:s.ptOptions)||{},i=l.mergeSections,u=i===void 0?!0:i,d=l.mergeProps,c=d===void 0?!1:d,p=a(t.originalValue),m=a(t.value);return p===void 0&&m===void 0?void 0:te(m)?m:te(p)?p:u||!u&&m?c?this._mergeProps(c,p,m):O(O({},p),m):m}return a(t)},_useGlobalPT:function(t,n,o){return this._usePT(this.globalPT,t,n,o)},_useDefaultPT:function(t,n,o){return this._usePT(this.defaultPT,t,n,o)},ptm:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};return this._getPTValue(this.pt,t,O(O({},this.$params),n))},ptmi:function(){var t,n=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",o=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},r=ee(this.$_attrsWithoutPT,this.ptm(n,o));return r?.hasOwnProperty("id")&&((t=r.id)!==null&&t!==void 0||(r.id=this.$id)),r},ptmo:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",o=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{};return this._getPTValue(t,n,O({instance:this},o),!1)},cx:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};return this.isUnstyled?void 0:this._getOptionValue(this.$style.classes,t,O(O({},this.$params),n))},sx:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:!0,o=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{};if(n){var r=this._getOptionValue(this.$style.inlineStyles,t,O(O({},this.$params),o)),a=this._getOptionValue(Cn.inlineStyles,t,O(O({},this.$params),o));return[a,r]}}},computed:{globalPT:function(){var t,n=this;return this._getPT((t=this.$primevueConfig)===null||t===void 0?void 0:t.pt,void 0,function(o){return ae(o,{instance:n})})},defaultPT:function(){var t,n=this;return this._getPT((t=this.$primevueConfig)===null||t===void 0?void 0:t.pt,void 0,function(o){return n._getOptionValue(o,n.$name,O({},n.$params))||ae(o,O({},n.$params))})},isUnstyled:function(){var t;return this.unstyled!==void 0?this.unstyled:(t=this.$primevueConfig)===null||t===void 0?void 0:t.unstyled},$id:function(){return this.$attrs.id||this.uid},$inProps:function(){var t,n=Object.keys(((t=this.$.vnode)===null||t===void 0?void 0:t.props)||{});return Object.fromEntries(Object.entries(this.$props).filter(function(o){var r=Ke(o,1),a=r[0];return n?.includes(a)}))},$theme:function(){var t;return(t=this.$primevueConfig)===null||t===void 0?void 0:t.theme},$style:function(){return O(O({classes:void 0,inlineStyles:void 0,load:function(){},loadCSS:function(){},loadStyle:function(){}},(this._getHostInstance(this)||{}).$style),this.$options.style)},$styleOptions:function(){var t;return{nonce:(t=this.$primevueConfig)===null||t===void 0||(t=t.csp)===null||t===void 0?void 0:t.nonce}},$primevueConfig:function(){var t;return(t=this.$primevue)===null||t===void 0?void 0:t.config},$name:function(){return this.$options.hostName||this.$.type.name},$params:function(){var t=this._getHostInstance(this)||this.$parent;return{instance:this,props:this.$props,state:this.$data,attrs:this.$attrs,parent:{instance:t,props:t?.$props,state:t?.$data,attrs:t?.$attrs}}},$_attrsPT:function(){return Object.entries(this.$attrs||{}).filter(function(t){var n=Ke(t,1),o=n[0];return o?.startsWith("pt:")}).reduce(function(t,n){var o=Ke(n,2),r=o[0],a=o[1],s=r.split(":"),l=Yr(s),i=Jt(l).slice(1);return i?.reduce(function(u,d,c,p){return!u[d]&&(u[d]=c===p.length-1?a:{}),u[d]},t),t},{})},$_attrsWithoutPT:function(){return Object.entries(this.$attrs||{}).filter(function(t){var n=Ke(t,1),o=n[0];return!(o!=null&&o.startsWith("pt:"))}).reduce(function(t,n){var o=Ke(n,2),r=o[0],a=o[1];return t[r]=a,t},{})}}},ea=`
.p-icon {
    display: inline-block;
    vertical-align: baseline;
    flex-shrink: 0;
}

.p-icon-spin {
    -webkit-animation: p-icon-spin 2s infinite linear;
    animation: p-icon-spin 2s infinite linear;
}

@-webkit-keyframes p-icon-spin {
    0% {
        -webkit-transform: rotate(0deg);
        transform: rotate(0deg);
    }
    100% {
        -webkit-transform: rotate(359deg);
        transform: rotate(359deg);
    }
}

@keyframes p-icon-spin {
    0% {
        -webkit-transform: rotate(0deg);
        transform: rotate(0deg);
    }
    100% {
        -webkit-transform: rotate(359deg);
        transform: rotate(359deg);
    }
}
`,ta=M.extend({name:"baseicon",css:ea});function st(e){"@babel/helpers - typeof";return st=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},st(e)}function An(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function Ln(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?An(Object(n),!0).forEach(function(o){na(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):An(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function na(e,t,n){return(t=oa(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function oa(e){var t=ra(e,"string");return st(t)=="symbol"?t:t+""}function ra(e,t){if(st(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(st(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var aa={name:"BaseIcon",extends:on,props:{label:{type:String,default:void 0},spin:{type:Boolean,default:!1}},style:ta,provide:function(){return{$pcIcon:this,$parentInstance:this}},methods:{pti:function(){var t=je(this.label);return Ln(Ln({},!this.isUnstyled&&{class:["p-icon",{"p-icon-spin":this.spin}]}),{},{role:t?void 0:"img","aria-label":t?void 0:this.label,"aria-hidden":t})}}},lo={name:"SpinnerIcon",extends:aa};function ia(e){return da(e)||ua(e)||la(e)||sa()}function sa(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function la(e,t){if(e){if(typeof e=="string")return Xt(e,t);var n={}.toString.call(e).slice(8,-1);return n==="Object"&&e.constructor&&(n=e.constructor.name),n==="Map"||n==="Set"?Array.from(e):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?Xt(e,t):void 0}}function ua(e){if(typeof Symbol<"u"&&e[Symbol.iterator]!=null||e["@@iterator"]!=null)return Array.from(e)}function da(e){if(Array.isArray(e))return Xt(e)}function Xt(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,o=Array(t);n<t;n++)o[n]=e[n];return o}function ca(e,t,n,o,r,a){return x(),L("svg",ee({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},e.pti()),ia(t[0]||(t[0]=[V("path",{d:"M6.99701 14C5.85441 13.999 4.72939 13.7186 3.72012 13.1832C2.71084 12.6478 1.84795 11.8737 1.20673 10.9284C0.565504 9.98305 0.165424 8.89526 0.041387 7.75989C-0.0826496 6.62453 0.073125 5.47607 0.495122 4.4147C0.917119 3.35333 1.59252 2.4113 2.46241 1.67077C3.33229 0.930247 4.37024 0.413729 5.4857 0.166275C6.60117 -0.0811796 7.76026 -0.0520535 8.86188 0.251112C9.9635 0.554278 10.9742 1.12227 11.8057 1.90555C11.915 2.01493 11.9764 2.16319 11.9764 2.31778C11.9764 2.47236 11.915 2.62062 11.8057 2.73C11.7521 2.78503 11.688 2.82877 11.6171 2.85864C11.5463 2.8885 11.4702 2.90389 11.3933 2.90389C11.3165 2.90389 11.2404 2.8885 11.1695 2.85864C11.0987 2.82877 11.0346 2.78503 10.9809 2.73C9.9998 1.81273 8.73246 1.26138 7.39226 1.16876C6.05206 1.07615 4.72086 1.44794 3.62279 2.22152C2.52471 2.99511 1.72683 4.12325 1.36345 5.41602C1.00008 6.70879 1.09342 8.08723 1.62775 9.31926C2.16209 10.5513 3.10478 11.5617 4.29713 12.1803C5.48947 12.7989 6.85865 12.988 8.17414 12.7157C9.48963 12.4435 10.6711 11.7264 11.5196 10.6854C12.3681 9.64432 12.8319 8.34282 12.8328 7C12.8328 6.84529 12.8943 6.69692 13.0038 6.58752C13.1132 6.47812 13.2616 6.41667 13.4164 6.41667C13.5712 6.41667 13.7196 6.47812 13.8291 6.58752C13.9385 6.69692 14 6.84529 14 7C14 8.85651 13.2622 10.637 11.9489 11.9497C10.6356 13.2625 8.85432 14 6.99701 14Z",fill:"currentColor"},null,-1)])),16)}lo.render=ca;var pa=`
    .p-badge {
        display: inline-flex;
        border-radius: dt('badge.border.radius');
        align-items: center;
        justify-content: center;
        padding: dt('badge.padding');
        background: dt('badge.primary.background');
        color: dt('badge.primary.color');
        font-size: dt('badge.font.size');
        font-weight: dt('badge.font.weight');
        min-width: dt('badge.min.width');
        height: dt('badge.height');
    }

    .p-badge-dot {
        width: dt('badge.dot.size');
        min-width: dt('badge.dot.size');
        height: dt('badge.dot.size');
        border-radius: 50%;
        padding: 0;
    }

    .p-badge-circle {
        padding: 0;
        border-radius: 50%;
    }

    .p-badge-secondary {
        background: dt('badge.secondary.background');
        color: dt('badge.secondary.color');
    }

    .p-badge-success {
        background: dt('badge.success.background');
        color: dt('badge.success.color');
    }

    .p-badge-info {
        background: dt('badge.info.background');
        color: dt('badge.info.color');
    }

    .p-badge-warn {
        background: dt('badge.warn.background');
        color: dt('badge.warn.color');
    }

    .p-badge-danger {
        background: dt('badge.danger.background');
        color: dt('badge.danger.color');
    }

    .p-badge-contrast {
        background: dt('badge.contrast.background');
        color: dt('badge.contrast.color');
    }

    .p-badge-sm {
        font-size: dt('badge.sm.font.size');
        min-width: dt('badge.sm.min.width');
        height: dt('badge.sm.height');
    }

    .p-badge-lg {
        font-size: dt('badge.lg.font.size');
        min-width: dt('badge.lg.min.width');
        height: dt('badge.lg.height');
    }

    .p-badge-xl {
        font-size: dt('badge.xl.font.size');
        min-width: dt('badge.xl.min.width');
        height: dt('badge.xl.height');
    }
`,ma={root:function(t){var n=t.props,o=t.instance;return["p-badge p-component",{"p-badge-circle":D(n.value)&&String(n.value).length===1,"p-badge-dot":je(n.value)&&!o.$slots.default,"p-badge-sm":n.size==="small","p-badge-lg":n.size==="large","p-badge-xl":n.size==="xlarge","p-badge-info":n.severity==="info","p-badge-success":n.severity==="success","p-badge-warn":n.severity==="warn","p-badge-danger":n.severity==="danger","p-badge-secondary":n.severity==="secondary","p-badge-contrast":n.severity==="contrast"}]}},fa=M.extend({name:"badge",style:pa,classes:ma}),ba={name:"BaseBadge",extends:on,props:{value:{type:[String,Number],default:null},severity:{type:String,default:null},size:{type:String,default:null}},style:fa,provide:function(){return{$pcBadge:this,$parentInstance:this}}};function lt(e){"@babel/helpers - typeof";return lt=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},lt(e)}function Nn(e,t,n){return(t=va(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function va(e){var t=ga(e,"string");return lt(t)=="symbol"?t:t+""}function ga(e,t){if(lt(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(lt(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var uo={name:"Badge",extends:ba,inheritAttrs:!1,computed:{dataP:function(){return Je(Nn(Nn({circle:this.value!=null&&String(this.value).length===1,empty:this.value==null&&!this.$slots.default},this.severity,this.severity),this.size,this.size))}}},ha=["data-p"];function ya(e,t,n,o,r,a){return x(),L("span",ee({class:e.cx("root"),"data-p":a.dataP},e.ptmi("root")),[Ge(e.$slots,"default",{},function(){return[He(Q(e.value),1)]})],16,ha)}uo.render=ya;function ut(e){"@babel/helpers - typeof";return ut=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},ut(e)}function jn(e,t){return $a(e)||wa(e,t)||Sa(e,t)||_a()}function _a(){throw new TypeError(`Invalid attempt to destructure non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function Sa(e,t){if(e){if(typeof e=="string")return In(e,t);var n={}.toString.call(e).slice(8,-1);return n==="Object"&&e.constructor&&(n=e.constructor.name),n==="Map"||n==="Set"?Array.from(e):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?In(e,t):void 0}}function In(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,o=Array(t);n<t;n++)o[n]=e[n];return o}function wa(e,t){var n=e==null?null:typeof Symbol<"u"&&e[Symbol.iterator]||e["@@iterator"];if(n!=null){var o,r,a,s,l=[],i=!0,u=!1;try{if(a=(n=n.call(e)).next,t!==0)for(;!(i=(o=a.call(n)).done)&&(l.push(o.value),l.length!==t);i=!0);}catch(d){u=!0,r=d}finally{try{if(!i&&n.return!=null&&(s=n.return(),Object(s)!==s))return}finally{if(u)throw r}}return l}}function $a(e){if(Array.isArray(e))return e}function Dn(e,t){var n=Object.keys(e);if(Object.getOwnPropertySymbols){var o=Object.getOwnPropertySymbols(e);t&&(o=o.filter(function(r){return Object.getOwnPropertyDescriptor(e,r).enumerable})),n.push.apply(n,o)}return n}function T(e){for(var t=1;t<arguments.length;t++){var n=arguments[t]!=null?arguments[t]:{};t%2?Dn(Object(n),!0).forEach(function(o){en(e,o,n[o])}):Object.getOwnPropertyDescriptors?Object.defineProperties(e,Object.getOwnPropertyDescriptors(n)):Dn(Object(n)).forEach(function(o){Object.defineProperty(e,o,Object.getOwnPropertyDescriptor(n,o))})}return e}function en(e,t,n){return(t=ka(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function ka(e){var t=Pa(e,"string");return ut(t)=="symbol"?t:t+""}function Pa(e,t){if(ut(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(ut(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var P={_getMeta:function(){return[_e(arguments.length<=0?void 0:arguments[0])||arguments.length<=0?void 0:arguments[0],ae(_e(arguments.length<=0?void 0:arguments[0])?arguments.length<=0?void 0:arguments[0]:arguments.length<=1?void 0:arguments[1])]},_getConfig:function(t,n){var o,r,a;return(o=(t==null||(r=t.instance)===null||r===void 0?void 0:r.$primevue)||(n==null||(a=n.ctx)===null||a===void 0||(a=a.appContext)===null||a===void 0||(a=a.config)===null||a===void 0||(a=a.globalProperties)===null||a===void 0?void 0:a.$primevue))===null||o===void 0?void 0:o.config},_getOptionValue:nn,_getPTValue:function(){var t,n,o=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},r=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},a=arguments.length>2&&arguments[2]!==void 0?arguments[2]:"",s=arguments.length>3&&arguments[3]!==void 0?arguments[3]:{},l=arguments.length>4&&arguments[4]!==void 0?arguments[4]:!0,i=function(){var $=P._getOptionValue.apply(P,arguments);return te($)||zn($)?{class:$}:$},u=((t=o.binding)===null||t===void 0||(t=t.value)===null||t===void 0?void 0:t.ptOptions)||((n=o.$primevueConfig)===null||n===void 0?void 0:n.ptOptions)||{},d=u.mergeSections,c=d===void 0?!0:d,p=u.mergeProps,m=p===void 0?!1:p,b=l?P._useDefaultPT(o,o.defaultPT(),i,a,s):void 0,y=P._usePT(o,P._getPT(r,o.$name),i,a,T(T({},s),{},{global:b||{}})),g=P._getPTDatasets(o,a);return c||!c&&y?m?P._mergeProps(o,m,b,y,g):T(T(T({},b),y),g):T(T({},y),g)},_getPTDatasets:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",o="data-pc-";return T(T({},n==="root"&&en({},"".concat(o,"name"),ye(t.$name))),{},en({},"".concat(o,"section"),ye(n)))},_getPT:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",o=arguments.length>2?arguments[2]:void 0,r=function(s){var l,i=o?o(s):s,u=ye(n);return(l=i?.[u])!==null&&l!==void 0?l:i};return t&&Object.hasOwn(t,"_usept")?{_usept:t._usept,originalValue:r(t.originalValue),value:r(t.value)}:r(t)},_usePT:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length>1?arguments[1]:void 0,o=arguments.length>2?arguments[2]:void 0,r=arguments.length>3?arguments[3]:void 0,a=arguments.length>4?arguments[4]:void 0,s=function(g){return o(g,r,a)};if(n&&Object.hasOwn(n,"_usept")){var l,i=n._usept||((l=t.$primevueConfig)===null||l===void 0?void 0:l.ptOptions)||{},u=i.mergeSections,d=u===void 0?!0:u,c=i.mergeProps,p=c===void 0?!1:c,m=s(n.originalValue),b=s(n.value);return m===void 0&&b===void 0?void 0:te(b)?b:te(m)?m:d||!d&&b?p?P._mergeProps(t,p,m,b):T(T({},m),b):b}return s(n)},_useDefaultPT:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},o=arguments.length>2?arguments[2]:void 0,r=arguments.length>3?arguments[3]:void 0,a=arguments.length>4?arguments[4]:void 0;return P._usePT(t,n,o,r,a)},_loadStyles:function(){var t,n=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},o=arguments.length>1?arguments[1]:void 0,r=arguments.length>2?arguments[2]:void 0,a=P._getConfig(o,r),s={nonce:a==null||(t=a.csp)===null||t===void 0?void 0:t.nonce};P._loadCoreStyles(n,s),P._loadThemeStyles(n,s),P._loadScopedThemeStyles(n,s),P._removeThemeListeners(n),n.$loadStyles=function(){return P._loadThemeStyles(n,s)},P._themeChangeListener(n.$loadStyles)},_loadCoreStyles:function(){var t,n,o=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},r=arguments.length>1?arguments[1]:void 0;if(!Pe.isStyleNameLoaded((t=o.$style)===null||t===void 0?void 0:t.name)&&(n=o.$style)!==null&&n!==void 0&&n.name){var a;M.loadCSS(r),(a=o.$style)===null||a===void 0||a.loadCSS(r),Pe.setLoadedStyleName(o.$style.name)}},_loadThemeStyles:function(){var t,n,o,r=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},a=arguments.length>1?arguments[1]:void 0;if(!(r!=null&&r.isUnstyled()||(r==null||(t=r.theme)===null||t===void 0?void 0:t.call(r))==="none")){if(!N.isStyleNameLoaded("common")){var s,l,i=((s=r.$style)===null||s===void 0||(l=s.getCommonTheme)===null||l===void 0?void 0:l.call(s))||{},u=i.primitive,d=i.semantic,c=i.global,p=i.style;M.load(u?.css,T({name:"primitive-variables"},a)),M.load(d?.css,T({name:"semantic-variables"},a)),M.load(c?.css,T({name:"global-variables"},a)),M.loadStyle(T({name:"global-style"},a),p),N.setLoadedStyleName("common")}if(!N.isStyleNameLoaded((n=r.$style)===null||n===void 0?void 0:n.name)&&(o=r.$style)!==null&&o!==void 0&&o.name){var m,b,y,g,_=((m=r.$style)===null||m===void 0||(b=m.getDirectiveTheme)===null||b===void 0?void 0:b.call(m))||{},$=_.css,j=_.style;(y=r.$style)===null||y===void 0||y.load($,T({name:"".concat(r.$style.name,"-variables")},a)),(g=r.$style)===null||g===void 0||g.loadStyle(T({name:"".concat(r.$style.name,"-style")},a),j),N.setLoadedStyleName(r.$style.name)}if(!N.isStyleNameLoaded("layer-order")){var v,k,B=(v=r.$style)===null||v===void 0||(k=v.getLayerOrderThemeCSS)===null||k===void 0?void 0:k.call(v);M.load(B,T({name:"layer-order",first:!0},a)),N.setLoadedStyleName("layer-order")}}},_loadScopedThemeStyles:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},n=arguments.length>1?arguments[1]:void 0,o=t.preset();if(o&&t.$attrSelector){var r,a,s,l=((r=t.$style)===null||r===void 0||(a=r.getPresetTheme)===null||a===void 0?void 0:a.call(r,o,"[".concat(t.$attrSelector,"]")))||{},i=l.css,u=(s=t.$style)===null||s===void 0?void 0:s.load(i,T({name:"".concat(t.$attrSelector,"-").concat(t.$style.name)},n));t.scopedStyleEl=u.el}},_themeChangeListener:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:function(){};Pe.clearLoadedStyleNames(),q.on("theme:change",t)},_removeThemeListeners:function(){var t=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{};q.off("theme:change",t.$loadStyles),t.$loadStyles=void 0},_hook:function(t,n,o,r,a,s){var l,i,u="on".concat(Qo(n)),d=P._getConfig(r,a),c=o?.$instance,p=P._usePT(c,P._getPT(r==null||(l=r.value)===null||l===void 0?void 0:l.pt,t),P._getOptionValue,"hooks.".concat(u)),m=P._useDefaultPT(c,d==null||(i=d.pt)===null||i===void 0||(i=i.directives)===null||i===void 0?void 0:i[t],P._getOptionValue,"hooks.".concat(u)),b={el:o,binding:r,vnode:a,prevVnode:s};p?.(c,b),m?.(c,b)},_mergeProps:function(){for(var t=arguments.length>1?arguments[1]:void 0,n=arguments.length,o=new Array(n>2?n-2:0),r=2;r<n;r++)o[r-2]=arguments[r];return Tt(t)?t.apply(void 0,o):ee.apply(void 0,o)},_extend:function(t){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{},o=function(l,i,u,d,c){var p,m,b,y;i._$instances=i._$instances||{};var g=P._getConfig(u,d),_=i._$instances[t]||{},$=je(_)?T(T({},n),n?.methods):{};i._$instances[t]=T(T({},_),{},{$name:t,$host:i,$binding:u,$modifiers:u?.modifiers,$value:u?.value,$el:_.$el||i||void 0,$style:T({classes:void 0,inlineStyles:void 0,load:function(){},loadCSS:function(){},loadStyle:function(){}},n?.style),$primevueConfig:g,$attrSelector:(p=i.$pd)===null||p===void 0||(p=p[t])===null||p===void 0?void 0:p.attrSelector,defaultPT:function(){return P._getPT(g?.pt,void 0,function(v){var k;return v==null||(k=v.directives)===null||k===void 0?void 0:k[t]})},isUnstyled:function(){var v,k;return((v=i._$instances[t])===null||v===void 0||(v=v.$binding)===null||v===void 0||(v=v.value)===null||v===void 0?void 0:v.unstyled)!==void 0?(k=i._$instances[t])===null||k===void 0||(k=k.$binding)===null||k===void 0||(k=k.value)===null||k===void 0?void 0:k.unstyled:g?.unstyled},theme:function(){var v;return(v=i._$instances[t])===null||v===void 0||(v=v.$primevueConfig)===null||v===void 0?void 0:v.theme},preset:function(){var v;return(v=i._$instances[t])===null||v===void 0||(v=v.$binding)===null||v===void 0||(v=v.value)===null||v===void 0?void 0:v.dt},ptm:function(){var v,k=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",B=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};return P._getPTValue(i._$instances[t],(v=i._$instances[t])===null||v===void 0||(v=v.$binding)===null||v===void 0||(v=v.value)===null||v===void 0?void 0:v.pt,k,T({},B))},ptmo:function(){var v=arguments.length>0&&arguments[0]!==void 0?arguments[0]:{},k=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"",B=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{};return P._getPTValue(i._$instances[t],v,k,B,!1)},cx:function(){var v,k,B=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",J=arguments.length>1&&arguments[1]!==void 0?arguments[1]:{};return(v=i._$instances[t])!==null&&v!==void 0&&v.isUnstyled()?void 0:P._getOptionValue((k=i._$instances[t])===null||k===void 0||(k=k.$style)===null||k===void 0?void 0:k.classes,B,T({},J))},sx:function(){var v,k=arguments.length>0&&arguments[0]!==void 0?arguments[0]:"",B=arguments.length>1&&arguments[1]!==void 0?arguments[1]:!0,J=arguments.length>2&&arguments[2]!==void 0?arguments[2]:{};return B?P._getOptionValue((v=i._$instances[t])===null||v===void 0||(v=v.$style)===null||v===void 0?void 0:v.inlineStyles,k,T({},J)):void 0}},$),i.$instance=i._$instances[t],(m=(b=i.$instance)[l])===null||m===void 0||m.call(b,i,u,d,c),i["$".concat(t)]=i.$instance,P._hook(t,l,i,u,d,c),i.$pd||(i.$pd={}),i.$pd[t]=T(T({},(y=i.$pd)===null||y===void 0?void 0:y[t]),{},{name:t,instance:i._$instances[t]})},r=function(l){var i,u,d,c=l._$instances[t],p=c?.watch,m=function(g){var _,$=g.newValue,j=g.oldValue;return p==null||(_=p.config)===null||_===void 0?void 0:_.call(c,$,j)},b=function(g){var _,$=g.newValue,j=g.oldValue;return p==null||(_=p["config.ripple"])===null||_===void 0?void 0:_.call(c,$,j)};c.$watchersCallback={config:m,"config.ripple":b},p==null||(i=p.config)===null||i===void 0||i.call(c,c?.$primevueConfig),xe.on("config:change",m),p==null||(u=p["config.ripple"])===null||u===void 0||u.call(c,c==null||(d=c.$primevueConfig)===null||d===void 0?void 0:d.ripple),xe.on("config:ripple:change",b)},a=function(l){var i=l._$instances[t].$watchersCallback;i&&(xe.off("config:change",i.config),xe.off("config:ripple:change",i["config.ripple"]),l._$instances[t].$watchersCallback=void 0)};return{created:function(l,i,u,d){l.$pd||(l.$pd={}),l.$pd[t]={name:t,attrSelector:cr("pd")},o("created",l,i,u,d)},beforeMount:function(l,i,u,d){var c;P._loadStyles((c=l.$pd[t])===null||c===void 0?void 0:c.instance,i,u),o("beforeMount",l,i,u,d),r(l)},mounted:function(l,i,u,d){var c;P._loadStyles((c=l.$pd[t])===null||c===void 0?void 0:c.instance,i,u),o("mounted",l,i,u,d)},beforeUpdate:function(l,i,u,d){o("beforeUpdate",l,i,u,d)},updated:function(l,i,u,d){var c;P._loadStyles((c=l.$pd[t])===null||c===void 0?void 0:c.instance,i,u),o("updated",l,i,u,d)},beforeUnmount:function(l,i,u,d){var c;a(l),P._removeThemeListeners((c=l.$pd[t])===null||c===void 0?void 0:c.instance),o("beforeUnmount",l,i,u,d)},unmounted:function(l,i,u,d){var c;(c=l.$pd[t])===null||c===void 0||(c=c.instance)===null||c===void 0||(c=c.scopedStyleEl)===null||c===void 0||(c=c.value)===null||c===void 0||c.remove(),o("unmounted",l,i,u,d)}}},extend:function(){var t=P._getMeta.apply(P,arguments),n=jn(t,2),o=n[0],r=n[1];return T({extend:function(){var s=P._getMeta.apply(P,arguments),l=jn(s,2),i=l[0],u=l[1];return P.extend(i,T(T(T({},r),r?.methods),u))}},P._extend(o,r))}},xa=`
    .p-ink {
        display: block;
        position: absolute;
        background: dt('ripple.background');
        border-radius: 100%;
        transform: scale(0);
        pointer-events: none;
    }

    .p-ink-active {
        animation: ripple 0.4s linear;
    }

    @keyframes ripple {
        100% {
            opacity: 0;
            transform: scale(2.5);
        }
    }
`,Oa={root:"p-ink"},Ta=M.extend({name:"ripple-directive",style:xa,classes:Oa}),Ca=P.extend({style:Ta});function dt(e){"@babel/helpers - typeof";return dt=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},dt(e)}function Ea(e){return ja(e)||Na(e)||La(e)||Aa()}function Aa(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function La(e,t){if(e){if(typeof e=="string")return tn(e,t);var n={}.toString.call(e).slice(8,-1);return n==="Object"&&e.constructor&&(n=e.constructor.name),n==="Map"||n==="Set"?Array.from(e):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?tn(e,t):void 0}}function Na(e){if(typeof Symbol<"u"&&e[Symbol.iterator]!=null||e["@@iterator"]!=null)return Array.from(e)}function ja(e){if(Array.isArray(e))return tn(e)}function tn(e,t){(t==null||t>e.length)&&(t=e.length);for(var n=0,o=Array(t);n<t;n++)o[n]=e[n];return o}function Rn(e,t,n){return(t=Ia(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Ia(e){var t=Da(e,"string");return dt(t)=="symbol"?t:t+""}function Da(e,t){if(dt(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(dt(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var Ra=Ca.extend("ripple",{watch:{"config.ripple":function(t){t?(this.createRipple(this.$host),this.bindEvents(this.$host),this.$host.setAttribute("data-pd-ripple",!0),this.$host.style.overflow="hidden",this.$host.style.position="relative"):(this.remove(this.$host),this.$host.removeAttribute("data-pd-ripple"))}},unmounted:function(t){this.remove(t)},timeout:void 0,methods:{bindEvents:function(t){t.addEventListener("mousedown",this.onMouseDown.bind(this))},unbindEvents:function(t){t.removeEventListener("mousedown",this.onMouseDown.bind(this))},createRipple:function(t){var n=this.getInk(t);n||(n=rr("span",Rn(Rn({role:"presentation","aria-hidden":!0,"data-p-ink":!0,"data-p-ink-active":!1,class:!this.isUnstyled()&&this.cx("root"),onAnimationEnd:this.onAnimationEnd.bind(this)},this.$attrSelector,""),"p-bind",this.ptm("root"))),t.appendChild(n),this.$el=n)},remove:function(t){var n=this.getInk(t);n&&(this.$host.style.overflow="",this.$host.style.position="",this.unbindEvents(t),n.removeEventListener("animationend",this.onAnimationEnd),n.remove())},onMouseDown:function(t){var n=this,o=t.currentTarget,r=this.getInk(o);if(!(!r||getComputedStyle(r,null).display==="none")){if(!this.isUnstyled()&&Xe(r,"p-ink-active"),r.setAttribute("data-p-ink-active","false"),!bn(r)&&!vn(r)){var a=Math.max(nr(o),lr(o));r.style.height=a+"px",r.style.width=a+"px"}var s=sr(o),l=t.pageX-s.left+document.body.scrollTop-vn(r)/2,i=t.pageY-s.top+document.body.scrollLeft-bn(r)/2;r.style.top=i+"px",r.style.left=l+"px",!this.isUnstyled()&&Ft(r,"p-ink-active"),r.setAttribute("data-p-ink-active","true"),this.timeout=setTimeout(function(){r&&(!n.isUnstyled()&&Xe(r,"p-ink-active"),r.setAttribute("data-p-ink-active","false"))},401)}},onAnimationEnd:function(t){this.timeout&&clearTimeout(this.timeout),!this.isUnstyled()&&Xe(t.currentTarget,"p-ink-active"),t.currentTarget.setAttribute("data-p-ink-active","false")},getInk:function(t){return t&&t.children?Ea(t.children).find(function(n){return ir(n,"data-pc-name")==="ripple"}):void 0}}}),Ma=`
    .p-button {
        display: inline-flex;
        cursor: pointer;
        user-select: none;
        align-items: center;
        justify-content: center;
        overflow: hidden;
        position: relative;
        color: dt('button.primary.color');
        background: dt('button.primary.background');
        border: 1px solid dt('button.primary.border.color');
        padding: dt('button.padding.y') dt('button.padding.x');
        font-size: 1rem;
        font-family: inherit;
        font-feature-settings: inherit;
        transition:
            background dt('button.transition.duration'),
            color dt('button.transition.duration'),
            border-color dt('button.transition.duration'),
            outline-color dt('button.transition.duration'),
            box-shadow dt('button.transition.duration');
        border-radius: dt('button.border.radius');
        outline-color: transparent;
        gap: dt('button.gap');
    }

    .p-button:disabled {
        cursor: default;
    }

    .p-button-icon-right {
        order: 1;
    }

    .p-button-icon-right:dir(rtl) {
        order: -1;
    }

    .p-button:not(.p-button-vertical) .p-button-icon:not(.p-button-icon-right):dir(rtl) {
        order: 1;
    }

    .p-button-icon-bottom {
        order: 2;
    }

    .p-button-icon-only {
        width: dt('button.icon.only.width');
        padding-inline-start: 0;
        padding-inline-end: 0;
        gap: 0;
    }

    .p-button-icon-only.p-button-rounded {
        border-radius: 50%;
        height: dt('button.icon.only.width');
    }

    .p-button-icon-only .p-button-label {
        visibility: hidden;
        width: 0;
    }

    .p-button-icon-only::after {
        content: " ";
        visibility: hidden;
        width: 0;
    }

    .p-button-sm {
        font-size: dt('button.sm.font.size');
        padding: dt('button.sm.padding.y') dt('button.sm.padding.x');
    }

    .p-button-sm .p-button-icon {
        font-size: dt('button.sm.font.size');
    }

    .p-button-sm.p-button-icon-only {
        width: dt('button.sm.icon.only.width');
    }

    .p-button-sm.p-button-icon-only.p-button-rounded {
        height: dt('button.sm.icon.only.width');
    }

    .p-button-lg {
        font-size: dt('button.lg.font.size');
        padding: dt('button.lg.padding.y') dt('button.lg.padding.x');
    }

    .p-button-lg .p-button-icon {
        font-size: dt('button.lg.font.size');
    }

    .p-button-lg.p-button-icon-only {
        width: dt('button.lg.icon.only.width');
    }

    .p-button-lg.p-button-icon-only.p-button-rounded {
        height: dt('button.lg.icon.only.width');
    }

    .p-button-vertical {
        flex-direction: column;
    }

    .p-button-label {
        font-weight: dt('button.label.font.weight');
    }

    .p-button-fluid {
        width: 100%;
    }

    .p-button-fluid.p-button-icon-only {
        width: dt('button.icon.only.width');
    }

    .p-button:not(:disabled):hover {
        background: dt('button.primary.hover.background');
        border: 1px solid dt('button.primary.hover.border.color');
        color: dt('button.primary.hover.color');
    }

    .p-button:not(:disabled):active {
        background: dt('button.primary.active.background');
        border: 1px solid dt('button.primary.active.border.color');
        color: dt('button.primary.active.color');
    }

    .p-button:focus-visible {
        box-shadow: dt('button.primary.focus.ring.shadow');
        outline: dt('button.focus.ring.width') dt('button.focus.ring.style') dt('button.primary.focus.ring.color');
        outline-offset: dt('button.focus.ring.offset');
    }

    .p-button .p-badge {
        min-width: dt('button.badge.size');
        height: dt('button.badge.size');
        line-height: dt('button.badge.size');
    }

    .p-button-raised {
        box-shadow: dt('button.raised.shadow');
    }

    .p-button-rounded {
        border-radius: dt('button.rounded.border.radius');
    }

    .p-button-secondary {
        background: dt('button.secondary.background');
        border: 1px solid dt('button.secondary.border.color');
        color: dt('button.secondary.color');
    }

    .p-button-secondary:not(:disabled):hover {
        background: dt('button.secondary.hover.background');
        border: 1px solid dt('button.secondary.hover.border.color');
        color: dt('button.secondary.hover.color');
    }

    .p-button-secondary:not(:disabled):active {
        background: dt('button.secondary.active.background');
        border: 1px solid dt('button.secondary.active.border.color');
        color: dt('button.secondary.active.color');
    }

    .p-button-secondary:focus-visible {
        outline-color: dt('button.secondary.focus.ring.color');
        box-shadow: dt('button.secondary.focus.ring.shadow');
    }

    .p-button-success {
        background: dt('button.success.background');
        border: 1px solid dt('button.success.border.color');
        color: dt('button.success.color');
    }

    .p-button-success:not(:disabled):hover {
        background: dt('button.success.hover.background');
        border: 1px solid dt('button.success.hover.border.color');
        color: dt('button.success.hover.color');
    }

    .p-button-success:not(:disabled):active {
        background: dt('button.success.active.background');
        border: 1px solid dt('button.success.active.border.color');
        color: dt('button.success.active.color');
    }

    .p-button-success:focus-visible {
        outline-color: dt('button.success.focus.ring.color');
        box-shadow: dt('button.success.focus.ring.shadow');
    }

    .p-button-info {
        background: dt('button.info.background');
        border: 1px solid dt('button.info.border.color');
        color: dt('button.info.color');
    }

    .p-button-info:not(:disabled):hover {
        background: dt('button.info.hover.background');
        border: 1px solid dt('button.info.hover.border.color');
        color: dt('button.info.hover.color');
    }

    .p-button-info:not(:disabled):active {
        background: dt('button.info.active.background');
        border: 1px solid dt('button.info.active.border.color');
        color: dt('button.info.active.color');
    }

    .p-button-info:focus-visible {
        outline-color: dt('button.info.focus.ring.color');
        box-shadow: dt('button.info.focus.ring.shadow');
    }

    .p-button-warn {
        background: dt('button.warn.background');
        border: 1px solid dt('button.warn.border.color');
        color: dt('button.warn.color');
    }

    .p-button-warn:not(:disabled):hover {
        background: dt('button.warn.hover.background');
        border: 1px solid dt('button.warn.hover.border.color');
        color: dt('button.warn.hover.color');
    }

    .p-button-warn:not(:disabled):active {
        background: dt('button.warn.active.background');
        border: 1px solid dt('button.warn.active.border.color');
        color: dt('button.warn.active.color');
    }

    .p-button-warn:focus-visible {
        outline-color: dt('button.warn.focus.ring.color');
        box-shadow: dt('button.warn.focus.ring.shadow');
    }

    .p-button-help {
        background: dt('button.help.background');
        border: 1px solid dt('button.help.border.color');
        color: dt('button.help.color');
    }

    .p-button-help:not(:disabled):hover {
        background: dt('button.help.hover.background');
        border: 1px solid dt('button.help.hover.border.color');
        color: dt('button.help.hover.color');
    }

    .p-button-help:not(:disabled):active {
        background: dt('button.help.active.background');
        border: 1px solid dt('button.help.active.border.color');
        color: dt('button.help.active.color');
    }

    .p-button-help:focus-visible {
        outline-color: dt('button.help.focus.ring.color');
        box-shadow: dt('button.help.focus.ring.shadow');
    }

    .p-button-danger {
        background: dt('button.danger.background');
        border: 1px solid dt('button.danger.border.color');
        color: dt('button.danger.color');
    }

    .p-button-danger:not(:disabled):hover {
        background: dt('button.danger.hover.background');
        border: 1px solid dt('button.danger.hover.border.color');
        color: dt('button.danger.hover.color');
    }

    .p-button-danger:not(:disabled):active {
        background: dt('button.danger.active.background');
        border: 1px solid dt('button.danger.active.border.color');
        color: dt('button.danger.active.color');
    }

    .p-button-danger:focus-visible {
        outline-color: dt('button.danger.focus.ring.color');
        box-shadow: dt('button.danger.focus.ring.shadow');
    }

    .p-button-contrast {
        background: dt('button.contrast.background');
        border: 1px solid dt('button.contrast.border.color');
        color: dt('button.contrast.color');
    }

    .p-button-contrast:not(:disabled):hover {
        background: dt('button.contrast.hover.background');
        border: 1px solid dt('button.contrast.hover.border.color');
        color: dt('button.contrast.hover.color');
    }

    .p-button-contrast:not(:disabled):active {
        background: dt('button.contrast.active.background');
        border: 1px solid dt('button.contrast.active.border.color');
        color: dt('button.contrast.active.color');
    }

    .p-button-contrast:focus-visible {
        outline-color: dt('button.contrast.focus.ring.color');
        box-shadow: dt('button.contrast.focus.ring.shadow');
    }

    .p-button-outlined {
        background: transparent;
        border-color: dt('button.outlined.primary.border.color');
        color: dt('button.outlined.primary.color');
    }

    .p-button-outlined:not(:disabled):hover {
        background: dt('button.outlined.primary.hover.background');
        border-color: dt('button.outlined.primary.border.color');
        color: dt('button.outlined.primary.color');
    }

    .p-button-outlined:not(:disabled):active {
        background: dt('button.outlined.primary.active.background');
        border-color: dt('button.outlined.primary.border.color');
        color: dt('button.outlined.primary.color');
    }

    .p-button-outlined.p-button-secondary {
        border-color: dt('button.outlined.secondary.border.color');
        color: dt('button.outlined.secondary.color');
    }

    .p-button-outlined.p-button-secondary:not(:disabled):hover {
        background: dt('button.outlined.secondary.hover.background');
        border-color: dt('button.outlined.secondary.border.color');
        color: dt('button.outlined.secondary.color');
    }

    .p-button-outlined.p-button-secondary:not(:disabled):active {
        background: dt('button.outlined.secondary.active.background');
        border-color: dt('button.outlined.secondary.border.color');
        color: dt('button.outlined.secondary.color');
    }

    .p-button-outlined.p-button-success {
        border-color: dt('button.outlined.success.border.color');
        color: dt('button.outlined.success.color');
    }

    .p-button-outlined.p-button-success:not(:disabled):hover {
        background: dt('button.outlined.success.hover.background');
        border-color: dt('button.outlined.success.border.color');
        color: dt('button.outlined.success.color');
    }

    .p-button-outlined.p-button-success:not(:disabled):active {
        background: dt('button.outlined.success.active.background');
        border-color: dt('button.outlined.success.border.color');
        color: dt('button.outlined.success.color');
    }

    .p-button-outlined.p-button-info {
        border-color: dt('button.outlined.info.border.color');
        color: dt('button.outlined.info.color');
    }

    .p-button-outlined.p-button-info:not(:disabled):hover {
        background: dt('button.outlined.info.hover.background');
        border-color: dt('button.outlined.info.border.color');
        color: dt('button.outlined.info.color');
    }

    .p-button-outlined.p-button-info:not(:disabled):active {
        background: dt('button.outlined.info.active.background');
        border-color: dt('button.outlined.info.border.color');
        color: dt('button.outlined.info.color');
    }

    .p-button-outlined.p-button-warn {
        border-color: dt('button.outlined.warn.border.color');
        color: dt('button.outlined.warn.color');
    }

    .p-button-outlined.p-button-warn:not(:disabled):hover {
        background: dt('button.outlined.warn.hover.background');
        border-color: dt('button.outlined.warn.border.color');
        color: dt('button.outlined.warn.color');
    }

    .p-button-outlined.p-button-warn:not(:disabled):active {
        background: dt('button.outlined.warn.active.background');
        border-color: dt('button.outlined.warn.border.color');
        color: dt('button.outlined.warn.color');
    }

    .p-button-outlined.p-button-help {
        border-color: dt('button.outlined.help.border.color');
        color: dt('button.outlined.help.color');
    }

    .p-button-outlined.p-button-help:not(:disabled):hover {
        background: dt('button.outlined.help.hover.background');
        border-color: dt('button.outlined.help.border.color');
        color: dt('button.outlined.help.color');
    }

    .p-button-outlined.p-button-help:not(:disabled):active {
        background: dt('button.outlined.help.active.background');
        border-color: dt('button.outlined.help.border.color');
        color: dt('button.outlined.help.color');
    }

    .p-button-outlined.p-button-danger {
        border-color: dt('button.outlined.danger.border.color');
        color: dt('button.outlined.danger.color');
    }

    .p-button-outlined.p-button-danger:not(:disabled):hover {
        background: dt('button.outlined.danger.hover.background');
        border-color: dt('button.outlined.danger.border.color');
        color: dt('button.outlined.danger.color');
    }

    .p-button-outlined.p-button-danger:not(:disabled):active {
        background: dt('button.outlined.danger.active.background');
        border-color: dt('button.outlined.danger.border.color');
        color: dt('button.outlined.danger.color');
    }

    .p-button-outlined.p-button-contrast {
        border-color: dt('button.outlined.contrast.border.color');
        color: dt('button.outlined.contrast.color');
    }

    .p-button-outlined.p-button-contrast:not(:disabled):hover {
        background: dt('button.outlined.contrast.hover.background');
        border-color: dt('button.outlined.contrast.border.color');
        color: dt('button.outlined.contrast.color');
    }

    .p-button-outlined.p-button-contrast:not(:disabled):active {
        background: dt('button.outlined.contrast.active.background');
        border-color: dt('button.outlined.contrast.border.color');
        color: dt('button.outlined.contrast.color');
    }

    .p-button-outlined.p-button-plain {
        border-color: dt('button.outlined.plain.border.color');
        color: dt('button.outlined.plain.color');
    }

    .p-button-outlined.p-button-plain:not(:disabled):hover {
        background: dt('button.outlined.plain.hover.background');
        border-color: dt('button.outlined.plain.border.color');
        color: dt('button.outlined.plain.color');
    }

    .p-button-outlined.p-button-plain:not(:disabled):active {
        background: dt('button.outlined.plain.active.background');
        border-color: dt('button.outlined.plain.border.color');
        color: dt('button.outlined.plain.color');
    }

    .p-button-text {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.primary.color');
    }

    .p-button-text:not(:disabled):hover {
        background: dt('button.text.primary.hover.background');
        border-color: transparent;
        color: dt('button.text.primary.color');
    }

    .p-button-text:not(:disabled):active {
        background: dt('button.text.primary.active.background');
        border-color: transparent;
        color: dt('button.text.primary.color');
    }

    .p-button-text.p-button-secondary {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.secondary.color');
    }

    .p-button-text.p-button-secondary:not(:disabled):hover {
        background: dt('button.text.secondary.hover.background');
        border-color: transparent;
        color: dt('button.text.secondary.color');
    }

    .p-button-text.p-button-secondary:not(:disabled):active {
        background: dt('button.text.secondary.active.background');
        border-color: transparent;
        color: dt('button.text.secondary.color');
    }

    .p-button-text.p-button-success {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.success.color');
    }

    .p-button-text.p-button-success:not(:disabled):hover {
        background: dt('button.text.success.hover.background');
        border-color: transparent;
        color: dt('button.text.success.color');
    }

    .p-button-text.p-button-success:not(:disabled):active {
        background: dt('button.text.success.active.background');
        border-color: transparent;
        color: dt('button.text.success.color');
    }

    .p-button-text.p-button-info {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.info.color');
    }

    .p-button-text.p-button-info:not(:disabled):hover {
        background: dt('button.text.info.hover.background');
        border-color: transparent;
        color: dt('button.text.info.color');
    }

    .p-button-text.p-button-info:not(:disabled):active {
        background: dt('button.text.info.active.background');
        border-color: transparent;
        color: dt('button.text.info.color');
    }

    .p-button-text.p-button-warn {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.warn.color');
    }

    .p-button-text.p-button-warn:not(:disabled):hover {
        background: dt('button.text.warn.hover.background');
        border-color: transparent;
        color: dt('button.text.warn.color');
    }

    .p-button-text.p-button-warn:not(:disabled):active {
        background: dt('button.text.warn.active.background');
        border-color: transparent;
        color: dt('button.text.warn.color');
    }

    .p-button-text.p-button-help {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.help.color');
    }

    .p-button-text.p-button-help:not(:disabled):hover {
        background: dt('button.text.help.hover.background');
        border-color: transparent;
        color: dt('button.text.help.color');
    }

    .p-button-text.p-button-help:not(:disabled):active {
        background: dt('button.text.help.active.background');
        border-color: transparent;
        color: dt('button.text.help.color');
    }

    .p-button-text.p-button-danger {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.danger.color');
    }

    .p-button-text.p-button-danger:not(:disabled):hover {
        background: dt('button.text.danger.hover.background');
        border-color: transparent;
        color: dt('button.text.danger.color');
    }

    .p-button-text.p-button-danger:not(:disabled):active {
        background: dt('button.text.danger.active.background');
        border-color: transparent;
        color: dt('button.text.danger.color');
    }

    .p-button-text.p-button-contrast {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.contrast.color');
    }

    .p-button-text.p-button-contrast:not(:disabled):hover {
        background: dt('button.text.contrast.hover.background');
        border-color: transparent;
        color: dt('button.text.contrast.color');
    }

    .p-button-text.p-button-contrast:not(:disabled):active {
        background: dt('button.text.contrast.active.background');
        border-color: transparent;
        color: dt('button.text.contrast.color');
    }

    .p-button-text.p-button-plain {
        background: transparent;
        border-color: transparent;
        color: dt('button.text.plain.color');
    }

    .p-button-text.p-button-plain:not(:disabled):hover {
        background: dt('button.text.plain.hover.background');
        border-color: transparent;
        color: dt('button.text.plain.color');
    }

    .p-button-text.p-button-plain:not(:disabled):active {
        background: dt('button.text.plain.active.background');
        border-color: transparent;
        color: dt('button.text.plain.color');
    }

    .p-button-link {
        background: transparent;
        border-color: transparent;
        color: dt('button.link.color');
    }

    .p-button-link:not(:disabled):hover {
        background: transparent;
        border-color: transparent;
        color: dt('button.link.hover.color');
    }

    .p-button-link:not(:disabled):hover .p-button-label {
        text-decoration: underline;
    }

    .p-button-link:not(:disabled):active {
        background: transparent;
        border-color: transparent;
        color: dt('button.link.active.color');
    }
`;function ct(e){"@babel/helpers - typeof";return ct=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},ct(e)}function he(e,t,n){return(t=Va(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Va(e){var t=Ba(e,"string");return ct(t)=="symbol"?t:t+""}function Ba(e,t){if(ct(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(ct(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var Wa={root:function(t){var n=t.instance,o=t.props;return["p-button p-component",he(he(he(he(he(he(he(he(he({"p-button-icon-only":n.hasIcon&&!o.label&&!o.badge,"p-button-vertical":(o.iconPos==="top"||o.iconPos==="bottom")&&o.label,"p-button-loading":o.loading,"p-button-link":o.link||o.variant==="link"},"p-button-".concat(o.severity),o.severity),"p-button-raised",o.raised),"p-button-rounded",o.rounded),"p-button-text",o.text||o.variant==="text"),"p-button-outlined",o.outlined||o.variant==="outlined"),"p-button-sm",o.size==="small"),"p-button-lg",o.size==="large"),"p-button-plain",o.plain),"p-button-fluid",n.hasFluid)]},loadingIcon:"p-button-loading-icon",icon:function(t){var n=t.props;return["p-button-icon",he({},"p-button-icon-".concat(n.iconPos),n.label)]},label:"p-button-label"},Ua=M.extend({name:"button",style:Ma,classes:Wa}),za={name:"BaseButton",extends:on,props:{label:{type:String,default:null},icon:{type:String,default:null},iconPos:{type:String,default:"left"},iconClass:{type:[String,Object],default:null},badge:{type:String,default:null},badgeClass:{type:[String,Object],default:null},badgeSeverity:{type:String,default:"secondary"},loading:{type:Boolean,default:!1},loadingIcon:{type:String,default:void 0},as:{type:[String,Object],default:"BUTTON"},asChild:{type:Boolean,default:!1},link:{type:Boolean,default:!1},severity:{type:String,default:null},raised:{type:Boolean,default:!1},rounded:{type:Boolean,default:!1},text:{type:Boolean,default:!1},outlined:{type:Boolean,default:!1},size:{type:String,default:null},variant:{type:String,default:null},plain:{type:Boolean,default:!1},fluid:{type:Boolean,default:null}},style:Ua,provide:function(){return{$pcButton:this,$parentInstance:this}}};function pt(e){"@babel/helpers - typeof";return pt=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(t){return typeof t}:function(t){return t&&typeof Symbol=="function"&&t.constructor===Symbol&&t!==Symbol.prototype?"symbol":typeof t},pt(e)}function X(e,t,n){return(t=Ha(t))in e?Object.defineProperty(e,t,{value:n,enumerable:!0,configurable:!0,writable:!0}):e[t]=n,e}function Ha(e){var t=qa(e,"string");return pt(t)=="symbol"?t:t+""}function qa(e,t){if(pt(e)!="object"||!e)return e;var n=e[Symbol.toPrimitive];if(n!==void 0){var o=n.call(e,t);if(pt(o)!="object")return o;throw new TypeError("@@toPrimitive must return a primitive value.")}return(t==="string"?String:Number)(e)}var Ue={name:"Button",extends:za,inheritAttrs:!1,inject:{$pcFluid:{default:null}},methods:{getPTOptions:function(t){var n=t==="root"?this.ptmi:this.ptm;return n(t,{context:{disabled:this.disabled}})}},computed:{disabled:function(){return this.$attrs.disabled||this.$attrs.disabled===""||this.loading},defaultAriaLabel:function(){return this.label?this.label+(this.badge?" "+this.badge:""):this.$attrs.ariaLabel},hasIcon:function(){return this.icon||this.$slots.icon},attrs:function(){return ee(this.asAttrs,this.a11yAttrs,this.getPTOptions("root"))},asAttrs:function(){return this.as==="BUTTON"?{type:"button",disabled:this.disabled}:void 0},a11yAttrs:function(){return{"aria-label":this.defaultAriaLabel,"data-pc-name":"button","data-p-disabled":this.disabled,"data-p-severity":this.severity}},hasFluid:function(){return je(this.fluid)?!!this.$pcFluid:this.fluid},dataP:function(){return Je(X(X(X(X(X(X(X(X(X(X({},this.size,this.size),"icon-only",this.hasIcon&&!this.label&&!this.badge),"loading",this.loading),"fluid",this.hasFluid),"rounded",this.rounded),"raised",this.raised),"outlined",this.outlined||this.variant==="outlined"),"text",this.text||this.variant==="text"),"link",this.link||this.variant==="link"),"vertical",(this.iconPos==="top"||this.iconPos==="bottom")&&this.label))},dataIconP:function(){return Je(X(X({},this.iconPos,this.iconPos),this.size,this.size))},dataLabelP:function(){return Je(X(X({},this.size,this.size),"icon-only",this.hasIcon&&!this.label&&!this.badge))}},components:{SpinnerIcon:lo,Badge:uo},directives:{ripple:Ra}},Ka=["data-p"],Fa=["data-p"];function Ga(e,t,n,o,r,a){var s=Ht("SpinnerIcon"),l=Ht("Badge"),i=Co("ripple");return e.asChild?Ge(e.$slots,"default",{key:1,class:Ee(e.cx("root")),a11yAttrs:a.a11yAttrs}):Eo((x(),Ce(Ao(e.as),ee({key:0,class:e.cx("root"),"data-p":a.dataP},a.attrs),{default:We(function(){return[Ge(e.$slots,"default",{},function(){return[e.loading?Ge(e.$slots,"loadingicon",ee({key:0,class:[e.cx("loadingIcon"),e.cx("icon")]},e.ptm("loadingIcon")),function(){return[e.loadingIcon?(x(),L("span",ee({key:0,class:[e.cx("loadingIcon"),e.cx("icon"),e.loadingIcon]},e.ptm("loadingIcon")),null,16)):(x(),Ce(s,ee({key:1,class:[e.cx("loadingIcon"),e.cx("icon")],spin:""},e.ptm("loadingIcon")),null,16,["class"]))]}):Ge(e.$slots,"icon",ee({key:1,class:[e.cx("icon")]},e.ptm("icon")),function(){return[e.icon?(x(),L("span",ee({key:0,class:[e.cx("icon"),e.icon,e.iconClass],"data-p":a.dataIconP},e.ptm("icon")),null,16,Ka)):Z("",!0)]}),e.label?(x(),L("span",ee({key:2,class:e.cx("label")},e.ptm("label"),{"data-p":a.dataLabelP}),Q(e.label),17,Fa)):Z("",!0),e.badge?(x(),Ce(l,{key:3,value:e.badge,class:Ee(e.badgeClass),severity:e.badgeSeverity,unstyled:e.unstyled,pt:e.ptm("pcBadge")},null,8,["value","class","severity","unstyled","pt"])):Z("",!0)]})]}),_:3},16,["class","data-p"])),[[i]])}Ue.render=Ga;const co=Symbol("host_api"),po=Symbol("axios"),mo=Symbol("proxy"),fo=Symbol("config"),Ya=Symbol("on_subscription");function Qa(){const e=Ot(co);if(!e)throw new Error("HostApi not provided");return e}function Za(){const e=Ot(po);if(!e)throw new Error("ProxyApiInstance not provided");return e}function Ja(){const e=Ot(mo);if(!e)throw new Error("WIPPY_INSTANCE not provided");return e}function Xa(){const e=Ot(fo);if(!e)throw new Error("WippyConfig not provided");return e}const gs={changeset:"keeper.changeset",git:"keeper.git",version:"registry:version"};async function ei(e){const{data:t}=await e.post("/api/v1/keeper/events/subscribe",{});return t}async function ti(e){const{data:t}=await e.post("/api/v1/keeper/events/unsubscribe",{});return t}const rn="keeper.events.muted",ze=R(!1),Ct=R(localStorage.getItem(rn)==="1"),wt=R(!1),mt=R(null);function bo(e){return e?.response?.data?.error||e?.message||"request failed"}async function vo(e,t=!1){if(!(Ct.value||wt.value)&&!(ze.value&&!t)){wt.value=!0;try{const n=await ei(e);ze.value=n.subscribed===!0,mt.value=null}catch(n){ze.value=!1,mt.value=bo(n)}finally{wt.value=!1}}}async function ni(e){if(Ct.value=!0,localStorage.setItem(rn,"1"),!!ze.value)try{await ti(e),ze.value=!1,mt.value=null}catch(t){mt.value=bo(t)}}async function oi(e){Ct.value=!1,localStorage.removeItem(rn),await vo(e,!0)}function ri(){return{subscribed:ze,muted:Ct,pending:wt,error:mt,ensureSubscribed:vo,mute:ni,unmute:oi}}async function hs(e){const{data:t}=await e.get("/api/v1/keeper/registry/namespaces");return t}async function ys(e,t={}){const n={limit:t.limit||200,offset:t.offset||0};t.namespace&&(n.namespace=t.namespace),t.kind&&(n.kind=t.kind),t.metaType&&(n["meta.type"]=t.metaType),t.query&&(n.q=t.query);const{data:o}=await e.get("/api/v1/keeper/registry/entries",{params:n});return o}async function _s(e,t){const{data:n}=await e.get("/api/v1/keeper/registry/entry",{params:{id:t}});return n}async function Ss(e,t,n){const{data:o}=await e.put("/api/v1/keeper/registry/entry",n,{params:{id:t}});return o}async function ws(e,t){const n={};t&&(n.namespace=t);const{data:o}=await e.get("/api/v1/keeper/state/graph",{params:n});return o}async function $s(e){const{data:t}=await e.get("/api/v1/keeper/env/list");return t}async function ks(e,t,n){const{data:o}=await e.post("/api/v1/keeper/env/set",{key:t,value:n});return o}async function Ps(e){const{data:t}=await e.get("/api/v1/keeper/sync/state");return t}async function xs(e){const{data:t}=await e.get("/api/v1/keeper/sync/config");return t}async function Os(e,t){const{data:n}=await e.put("/api/v1/keeper/sync/config",{managed_namespaces:t});return n}async function Ts(e){const{data:t}=await e.post("/api/v1/keeper/sync/download");return t}async function Cs(e){const{data:t}=await e.post("/api/v1/keeper/sync/upload");return t}async function Es(e){const{data:t}=await e.post("/api/v1/keeper/sync/undo");return t}async function As(e){const{data:t}=await e.post("/api/v1/keeper/sync/redo");return t}const Ut={"ns.definition":"var(--p-info-500)","ns.requirement":"var(--p-warn-500)","ns.dependency":"var(--p-accent-400)","http.service":"var(--p-success-500)","http.router":"var(--p-success-500)","http.endpoint":"var(--p-info-500)","http.static":"var(--p-info-500)","function.lua":"var(--p-warn-500)","library.lua":"var(--p-warn-500)","process.lua":"var(--p-warn-500)","registry.entry":"var(--p-accent-500)","db.sql.sqlite":"var(--p-accent-500)","fs.directory":"var(--p-text-muted-color)","fs.embed":"var(--p-text-muted-color)","process.host":"var(--p-info-500)","store.memory":"var(--p-accent-500)","store.sql":"var(--p-accent-500)","env.variable":"var(--p-text-muted-color)","env.composite":"var(--p-text-muted-color)","env.file":"var(--p-text-muted-color)","env.os":"var(--p-text-muted-color)","env.memory":"var(--p-text-muted-color)","security.policy":"var(--p-danger-500)","view.page":"var(--p-info-500)","view.component":"var(--p-info-500)","queue.memory":"var(--p-accent-500)","queue.consumer":"var(--p-accent-500)","template.set":"var(--p-warn-500)",contract:"var(--p-accent-400)","agent.gen1":"var(--p-warn-500)","agent.trait":"var(--p-warn-500)","llm.model":"var(--p-accent-500)",tool:"var(--p-info-500)"},zt={"ns.definition":"tabler:package","ns.requirement":"tabler:plug","ns.dependency":"tabler:link","http.service":"tabler:server","http.router":"tabler:route","http.endpoint":"tabler:api","http.static":"tabler:file","function.lua":"tabler:code","library.lua":"tabler:book","process.lua":"tabler:code","registry.entry":"tabler:database","db.sql.sqlite":"tabler:database","fs.directory":"tabler:folder","fs.embed":"tabler:folder","process.host":"tabler:cpu","store.memory":"tabler:database","store.sql":"tabler:database","env.variable":"tabler:variable","env.composite":"tabler:variable","env.file":"tabler:variable","env.os":"tabler:variable","env.memory":"tabler:variable","security.policy":"tabler:shield-check","view.page":"tabler:browser","view.component":"tabler:components","queue.memory":"tabler:list","queue.consumer":"tabler:player-play","template.set":"tabler:template",contract:"tabler:file-certificate","agent.gen1":"tabler:robot","agent.trait":"tabler:sparkles","llm.model":"tabler:brain",tool:"tabler:tool"};function $t(e,t){return t&&Ut[t]?Ut[t]:Ut[e]||"var(--p-text-muted-color)"}function go(e,t){return t&&zt[t]?zt[t]:zt[e]||"tabler:circle"}async function Ls(e,t=100,n=0){const{data:o}=await e.get("/api/v1/sessions",{params:{limit:t,offset:n}});return o}async function Ns(e,t){const{data:n}=await e.get("/api/v1/sessions/get",{params:{session_id:t}});return n}async function js(e,t,n=50,o=""){const{data:r}=await e.get("/api/v1/sessions/messages",{params:{session_id:t,limit:n,cursor:o}});return r}function Is(e){return!e||e===0?"0":e>=1e6?(e/1e6).toFixed(1)+"M":e>=1e3?(e/1e3).toFixed(1)+"K":e.toString()}function Mn(e){if(!e)return"";let t;typeof e=="number"?e>1e15?t=e/1e6:e>1e12?t=e/1e3:e>1e10?t=e:t=e*1e3:t=new Date(e).getTime();const n=new Date(t);if(isNaN(n.getTime()))return"";const r=Math.floor((new Date().getTime()-n.getTime())/1e3);if(r<60)return"just now";const a=Math.floor(r/60);if(a<60)return`${a}m ago`;const s=Math.floor(a/60);if(s<24)return`${s}h ago`;const l=Math.floor(s/24);if(l<30)return`${l}d ago`;const i=Math.floor(l/30);return i<12?`${i}mo ago`:`${Math.floor(i/12)}y ago`}function Ds(e){return e?new Date(typeof e=="number"?e*1e3:e).toLocaleString():"N/A"}const ai={key:0,class:"status-dropdown"},ii=["onClick"],si={key:0,class:"plugin-tag",title:"Provided by a registered plugin"},li=Ne({__name:"AppNavDropdown",props:{icon:{},label:{},items:{},open:{type:Boolean},active:{type:Boolean},currentName:{},wrapClass:{}},emits:["toggle","navigate"],setup(e,{emit:t}){const n=t;function o(r){n("navigate",r)}return(r,a)=>(x(),L("div",{class:Ee(["relative",e.wrapClass])},[I(E(Ue),{variant:"text",class:Ee(["k-btn-nav relative !gap-1.5",{"k-btn-active":e.active}]),onClick:a[0]||(a[0]=s=>n("toggle"))},{default:We(()=>[I(E(G),{icon:e.icon,class:"w-3.5 h-3.5"},null,8,["icon"]),He(" "+Q(e.label)+" ",1),I(E(G),{icon:"tabler:chevron-down",class:"w-2.5 h-2.5",style:{opacity:"0.5"}})]),_:1},8,["class"]),e.open?(x(),L("div",ai,[(x(!0),L(et,null,tt(e.items,s=>(x(),L("button",{key:s.name,class:Ee(["status-item",{"status-item--active":e.currentName===s.name}]),onClick:l=>o(s.path)},[I(E(G),{icon:s.icon,class:"w-3.5 h-3.5"},null,8,["icon"]),He(" "+Q(s.label)+" ",1),s.name.startsWith("plugin:")?(x(),L("span",si,"plugin")):Z("",!0)],10,ii))),128))])):Z("",!0)],2))}}),an=(e,t)=>{const n=e.__vccOpts||e;for(const[o,r]of t)n[o]=r;return n},Fe=an(li,[["__scopeId","data-v-6d403115"]]),ui={class:"truncate",style:{"max-width":"80px"}},di={key:1,class:"relative agent-dropdown-wrap"},ci={key:0,class:"agent-dropdown"},pi=["onClick"],mi={class:"agent-item-copy"},fi={class:"agent-item-title"},bi={key:0,class:"agent-item-comment"},vi=Ne({__name:"AppAgentLauncher",props:{agents:{},open:{type:Boolean}},emits:["toggle","start"],setup(e,{emit:t}){const n=t;return(o,r)=>e.agents.length===1?(x(),L("button",{key:0,class:"ask-btn",onClick:r[0]||(r[0]=a=>n("start",e.agents[0].start_token))},[I(E(G),{icon:e.agents[0].icon||"tabler:message-bolt",class:"w-3.5 h-3.5"},null,8,["icon"]),V("span",ui,Q(e.agents[0].title||"Ask"),1)])):e.agents.length>1?(x(),L("div",di,[V("button",{class:"ask-btn",onClick:r[1]||(r[1]=a=>n("toggle"))},[I(E(G),{icon:"tabler:message-bolt",class:"w-3.5 h-3.5"}),r[2]||(r[2]=He(" Ask ",-1)),I(E(G),{icon:"tabler:chevron-down",class:"w-2.5 h-2.5",style:{opacity:"0.6"}})]),e.open?(x(),L("div",ci,[(x(!0),L(et,null,tt(e.agents,a=>(x(),L("button",{key:a.id,class:"agent-item",onClick:s=>n("start",a.start_token)},[I(E(G),{icon:a.icon||"tabler:robot",class:"agent-item-icon"},null,8,["icon"]),V("span",mi,[V("span",fi,Q(a.title||a.id),1),a.comment?(x(),L("span",bi,Q(a.comment),1)):Z("",!0)])],8,pi))),128))])):Z("",!0)])):Z("",!0)}}),gi=an(vi,[["__scopeId","data-v-eeb14e8e"]]),hi={key:0,class:"flex items-center gap-1.5 text-xs pl-2",style:{color:"var(--p-text-muted-color)","border-left":"1px solid var(--p-content-border-color)"}},yi={class:"truncate max-w-[100px]"},_i=Ne({__name:"AppUserChip",props:{user:{}},emits:["logout"],setup(e,{emit:t}){const n=t;return(o,r)=>e.user?(x(),L("div",hi,[V("span",yi,Q(e.user.full_name||e.user.email),1),I(E(Ue),{class:"k-btn-icon !w-6 !h-6 !p-0 !rounded-full",title:"Logout",onClick:r[0]||(r[0]=a=>n("logout"))},{default:We(()=>[I(E(G),{icon:"tabler:logout",class:"w-3 h-3"})]),_:1})])):Z("",!0)}}),Si={class:"search-modal"},wi={class:"search-header"},$i=["value"],ki={key:0,class:"search-results"},Pi=["onClick"],xi={class:"flex-1 min-w-0"},Oi={class:"text-[11px] font-mono truncate",style:{color:"var(--p-text-color)"}},Ti={key:0,class:"text-[9px] truncate",style:{color:"var(--p-text-muted-color)"}},Ci={key:1,class:"search-empty"},Ei={key:2,class:"search-hints"},Ai=["onClick"],Li={class:"text-[10px] font-mono",style:{color:"var(--p-primary-color)"}},Ni={class:"text-[10px]",style:{color:"var(--p-text-muted-color)"}},ji=Ne({__name:"AppGlobalSearch",props:{open:{type:Boolean},query:{},results:{},loading:{type:Boolean},hints:{}},emits:["update:query","close","search-input","select","apply-hint"],setup(e,{emit:t}){const n=t;function o(r){r.length>0&&n("select",r[0])}return(r,a)=>(x(),Ce(Lo,{to:"body"},[e.open?(x(),L("div",{key:0,class:"search-overlay",onClick:a[3]||(a[3]=No(s=>n("close"),["self"]))},[V("div",Si,[V("div",wi,[I(E(G),{icon:"tabler:search",class:"w-4 h-4 shrink-0",style:{color:"var(--p-text-muted-color)"}}),V("input",{value:e.query,onInput:a[0]||(a[0]=s=>{n("update:query",s.target.value),n("search-input")}),onKeydown:[a[1]||(a[1]=cn(s=>n("close"),["escape"])),a[2]||(a[2]=cn(s=>o(e.results),["enter"]))],class:"global-search-input",placeholder:"Search entries, functions, configs...",autofocus:""},null,40,$i),e.loading?(x(),Ce(E(G),{key:0,icon:"tabler:loader-2",class:"w-3.5 h-3.5 animate-spin",style:{color:"var(--p-primary-color)"}})):Z("",!0),a[4]||(a[4]=V("kbd",{class:"search-kbd"},"Esc",-1))]),e.results.length>0?(x(),L("div",ki,[(x(!0),L(et,null,tt(e.results,s=>(x(),L("div",{key:s.id,class:"search-item",onClick:l=>n("select",s)},[I(E(G),{icon:s.icon||E(go)(s.kind),class:"w-3 h-3 shrink-0",style:qt({color:s.color||E($t)(s.kind)})},null,8,["icon","style"]),V("div",xi,[V("div",Oi,Q(s.id),1),s.snippet?(x(),L("div",Ti,Q(s.snippet),1)):Z("",!0)]),V("span",{class:"text-[8px] px-1 rounded",style:qt({color:s.color||E($t)(s.kind),background:`color-mix(in srgb, ${s.color||E($t)(s.kind)} 12%, transparent)`})},Q(s.kind),5)],8,Pi))),128))])):e.query&&!e.loading?(x(),L("div",Ci,"No results")):e.query?Z("",!0):(x(),L("div",Ei,[(x(!0),L(et,null,tt(e.hints,s=>(x(),L("div",{key:s.prefix,class:"search-hint",onClick:l=>n("apply-hint",s.prefix)},[I(E(G),{icon:s.icon,class:"w-3 h-3 shrink-0",style:{color:"var(--p-text-muted-color)"}},null,8,["icon"]),V("span",Li,Q(s.prefix||"*"),1),V("span",Ni,Q(s.desc),1)],8,Ai))),128))]))])])):Z("",!0)]))}}),Ii={class:"h-full flex flex-col"},Di={class:"shrink-0 h-10 flex items-center px-3 gap-3",style:{background:"var(--p-content-background)","border-bottom":"1px solid var(--p-content-border-color)"}},Ri={class:"flex items-center gap-0.5 flex-1"},Mi={class:"flex items-center gap-1.5 shrink-0"},Vi={key:0,class:"activity-live"},Bi={class:"flex-1 overflow-y-auto",style:{background:"color-mix(in srgb, var(--p-content-background) 94%, var(--p-text-color) 6%)"}},Wi={key:0,class:"h-full flex items-center justify-center gap-2 text-sm",style:{color:"var(--p-text-muted-color)"}},Ui=Ne({__name:"app",setup(e){const t=Wn(),n=Do(),o=Za(),r=Xa(),a=Qa(),s=Ja(),l=ri(),i=l.subscribed,u=l.muted,d=R(0),c=R(0),p=R(""),m=new Set(["sessions","session-detail","workflow","dataflow-detail"]),b=K(()=>p.value!==""&&!m.has(String(n.name)));function y(f){if(f?.status===403)return"Keeper is available to administrators only.";const{code:S,error:H,details:w}=f?.data??{};return S==="KEEPER_ADMIN_LOOKUP_FAILED"?H:String(S).startsWith("KEEPER_CONFIG_")?`${H}: ${w?.requirement}`:""}let g=null,_=null,$=null;async function j(){try{const{data:f}=await o.get("/api/v1/keeper/logger/stats");f.success&&f.stats?.counters&&(d.value=f.stats.counters.error||0,c.value=f.stats.counters.warn||0)}catch(f){p.value=y(f?.response)}}const v=[{path:"/",name:"dashboard",label:"Home",icon:"tabler:layout-dashboard"}],k=[{path:"/settings/environment",name:"settings-environment",label:"Environment",icon:"tabler:variable"},{path:"/settings/registry",name:"settings-registry",label:"Registry",icon:"tabler:database"},{path:"/settings/hub",name:"settings-hub",label:"Wippy Hub",icon:"tabler:cloud"},{path:"/mcp",name:"mcp",label:"MCP",icon:"tabler:plug-connected"}],B=[{path:"/sessions",name:"sessions",label:"Sessions",icon:"tabler:list"},{path:"/dataflows",name:"workflow",label:"Dataflows",icon:"tabler:git-merge"},{path:"/system",name:"system",label:"System",icon:"tabler:activity"},{path:"/logs",name:"logs",label:"Logs",icon:"tabler:file-text"}],J=[],me=[{path:"/structure",name:"structure",label:"Registry",icon:"tabler:binary-tree"},{path:"/agents",name:"agents",label:"Agents",icon:"tabler:robot"},{path:"/models",name:"models",label:"Models",icon:"tabler:brain"},{path:"/tools",name:"tools",label:"Tools",icon:"tabler:tool"},{path:"/traits",name:"traits",label:"Traits",icon:"tabler:sparkles"},{path:"/endpoints",name:"endpoints",label:"Endpoints",icon:"tabler:api"},{path:"/policies",name:"policies",label:"Policies",icon:"tabler:shield-check"}],fe=[{path:"/tasks",name:"tasks",label:"Pipeline",icon:"tabler:git-merge"},{path:"/changes",name:"changes",label:"Changes",icon:"tabler:git-branch"},{path:"/components",name:"components",label:"Components",icon:"tabler:puzzle"},{path:"/knowledge",name:"knowledge",label:"Knowledge",icon:"tabler:brain"},{path:"/tests",name:"tests",label:"Tests",icon:"tabler:test-pipe"}],ne=R([]);async function be(){try{const f=r.apiRoutes?.pages,S=f?.["@prefix"]??"/api/public/pages",H=f?.list??"@/list",w=H.startsWith("@/")?S.replace(/\/$/,"")+H.slice(1):H,{data:W}=await o.get(w);if(!W?.success||!Array.isArray(W.pages))return;ne.value=W.pages.filter(C=>C.announced&&C.id.startsWith("keeper.")&&C.id!=="keeper:main").sort((C,h)=>(C.order||9999)-(h.order||9999)||C.title.localeCompare(h.title)).map(C=>({path:`/plugin/${C.id}`,name:`plugin:${C.id}`,label:C.title||C.name,icon:C.icon||"tabler:puzzle",group:C.group||"develop"}))}catch{}}const ve=K(()=>[...B,...ne.value.filter(f=>f.group==="observe")]),ge=K(()=>[...me,...ne.value.filter(f=>f.group==="structure")]),ue=K(()=>[...fe,...ne.value.filter(f=>f.group==="develop"||!f.group)]),de=K(()=>[...J,...ne.value.filter(f=>f.group==="status")]),ie=R(!1),oe=R(!1),se=R(!1),le=R(!1),Y=R(!1),U=R(!1),Se=K(()=>new Set(de.value.map(f=>f.name))),De=K(()=>new Set(ge.value.map(f=>f.name))),$e=K(()=>new Set(ue.value.map(f=>f.name))),ft=K(()=>new Set(ve.value.map(f=>f.name))),bt=K(()=>new Set(k.map(f=>f.name))),z=K(()=>n.name),Et=K(()=>Se.value.has(String(z.value))),At=K(()=>De.value.has(String(z.value))),Lt=K(()=>$e.value.has(String(z.value))),Nt=K(()=>ft.value.has(String(z.value))||z.value==="session-detail"||z.value==="dataflow-detail"),jt=K(()=>bt.value.has(String(z.value))||z.value==="settings"),vt=R(null);function Re(f){t.push(f)}function It(){ie.value=!1,oe.value=!1,se.value=!1,le.value=!1,Y.value=!1,U.value=!1}function Oe(f){Re(f),It()}async function Dt(){try{const{data:f}=await o.get("/api/v1/user/me");f.success&&f.user&&(vt.value={email:f.user.email,full_name:f.user.full_name})}catch{}}const gt=R([]);async function Rt(){try{const{data:f}=await o.get("/api/v1/keeper/agents/list",{params:{public_only:!0}});gt.value=f.agents||[]}catch{}}function Mt(f){a.startChat(f,{sidebar:!0}),U.value=!1}const ke=R(!1),Te=R(""),re=R([]),qe=R(!1);let Vt=null;const ho=[{prefix:"session:",desc:"Search sessions by title or ID",icon:"tabler:list"},{prefix:"dataflow:",desc:"Search dataflows",icon:"tabler:git-merge"},{prefix:"agent:",desc:"Search agents",icon:"tabler:robot"},{prefix:"model:",desc:"Search LLM models",icon:"tabler:brain"},{prefix:"tool:",desc:"Search tools",icon:"tabler:tool"},{prefix:"endpoint:",desc:"Search HTTP endpoints",icon:"tabler:api"},{prefix:"",desc:"Search all registry entries",icon:"tabler:search"}];async function sn(){const f=Te.value.trim();if(!f){re.value=[];return}qe.value=!0;try{const S=f.indexOf(":"),H=S>0?f.slice(0,S).toLowerCase():"",w=S>0?f.slice(S+1).trim():f;if(H==="session"){const{data:W}=await o.get("/api/v1/sessions",{params:{limit:20}}),C=(W.sessions||[]).filter(h=>!w||h.title?.toLowerCase().includes(w.toLowerCase())||h.session_id?.includes(w)||h.current_agent?.toLowerCase().includes(w.toLowerCase()));re.value=C.slice(0,15).map(h=>({id:h.title||h.session_id?.slice(0,12)+"...",kind:h.current_agent||"session",snippet:[h.current_model,h.status,Mn(h.last_message_date||h.start_date)].filter(Boolean).join(" · "),icon:"tabler:message",color:"var(--p-info-500)",route:"/session/"+h.session_id}))}else if(H==="dataflow"){const{data:W}=await o.get("/api/v1/dataflows",{params:{limit:20}}),C=(W.dataflows||[]).filter(h=>!w||h.metadata?.title?.toLowerCase().includes(w.toLowerCase())||h.dataflow_id?.includes(w));re.value=C.slice(0,15).map(h=>({id:h.metadata?.title||h.dataflow_id?.slice(0,12)+"...",kind:h.status||"dataflow",snippet:[h.type,Mn(h.created_at)].filter(Boolean).join(" · "),icon:"tabler:git-merge",color:h.status==="running"?"var(--p-success-500)":h.status==="failed"?"var(--p-danger-500)":"var(--p-info-500)",route:"/dataflow/"+h.dataflow_id}))}else if(H==="agent"){const{data:W}=await o.get("/api/v1/keeper/registry/entries",{params:{"meta.type":"agent.gen1",limit:100}}),C=(W.entries||[]).filter(h=>!w||h.id.toLowerCase().includes(w.toLowerCase())||h.meta?.title?.toLowerCase().includes(w.toLowerCase()));re.value=C.slice(0,15).map(h=>({id:h.id,kind:h.kind,snippet:h.meta?.title||"",icon:"tabler:robot",color:"var(--p-warn-500)",route:"/structure?entry="+h.id}))}else if(H==="model"){const{data:W}=await o.get("/api/v1/keeper/registry/entries",{params:{"meta.type":"llm.model",limit:100}}),C=(W.entries||[]).filter(h=>!w||h.id.toLowerCase().includes(w.toLowerCase())||h.meta?.title?.toLowerCase().includes(w.toLowerCase()));re.value=C.slice(0,15).map(h=>({id:h.id,kind:h.kind,snippet:h.meta?.title||"",icon:"tabler:brain",color:"var(--p-accent-500)",route:"/structure?entry="+h.id}))}else if(H==="tool"){const{data:W}=await o.get("/api/v1/keeper/registry/entries",{params:{"meta.type":"tool",limit:100}}),C=(W.entries||[]).filter(h=>!w||h.id.toLowerCase().includes(w.toLowerCase())||h.meta?.title?.toLowerCase().includes(w.toLowerCase()));re.value=C.slice(0,15).map(h=>({id:h.id,kind:h.kind,snippet:h.meta?.comment||h.meta?.llm_alias||"",icon:"tabler:tool",color:"var(--p-info-500)",route:"/structure?entry="+h.id}))}else if(H==="endpoint"){const{data:W}=await o.get("/api/v1/keeper/registry/entries",{params:{kind:"http.endpoint",limit:200}}),C=(W.entries||[]).filter(h=>!w||h.id.toLowerCase().includes(w.toLowerCase()));re.value=C.slice(0,15).map(h=>({id:h.id,kind:h.kind,snippet:h.meta?.comment||"",icon:"tabler:api",color:"var(--p-info-500)",route:"/structure?entry="+h.id}))}else{const{data:W}=await o.get("/api/v1/keeper/state/search",{params:{q:f,limit:30}});re.value=(W.results||[]).map(C=>({id:C.id,kind:C.kind,snippet:C.snippet,icon:go(C.kind),color:$t(C.kind),route:"/structure?entry="+C.id}))}}catch{re.value=[]}finally{qe.value=!1}}function yo(){Vt&&clearTimeout(Vt),Vt=window.setTimeout(sn,300)}function _o(f){Te.value=f,sn(),window.setTimeout(()=>{const S=document.querySelector(".global-search-input");S&&(S.focus(),S.setSelectionRange(f.length,f.length))},10)}function So(f){if(ke.value=!1,Te.value="",re.value=[],f.route)if(f.route.includes("?")){const[S,H]=f.route.split("?"),w=Object.fromEntries(new URLSearchParams(H));t.push({path:S,query:w})}else t.push(f.route)}function ln(f){(f.ctrlKey||f.metaKey)&&f.shiftKey&&(f.key==="F"||f.key==="f")&&(f.preventDefault(),ke.value=!0,setTimeout(()=>document.querySelector(".global-search-input")?.focus(),50)),f.key==="Escape"&&ke.value&&(ke.value=!1)}function wo(){a.logout()}Ve(()=>n.fullPath,()=>{try{const f={page:n.name,path:n.fullPath};n.query.entry&&(f.selected_entry=n.query.entry),n.query.ns&&(f.namespace=n.query.ns),a.setContext(f)}catch{}});function un(f){const S=f.target;S.closest(".status-dropdown-wrap")||(ie.value=!1),S.closest(".structure-dropdown-wrap")||(oe.value=!1),S.closest(".develop-dropdown-wrap")||(se.value=!1),S.closest(".observe-dropdown-wrap")||(le.value=!1),S.closest(".settings-dropdown-wrap")||(Y.value=!1),S.closest(".agent-dropdown-wrap")||(U.value=!1)}return Bn(()=>{g=s.on("action:navigate",f=>{const S=f?.data?.path||f?.path;S&&t.push(S)}),_=s.on("keeper.logs",f=>{const S=f?.data?.counters||f?.counters;S&&(d.value=S.error||0,c.value=S.warn||0)}),$=s.on("welcome",()=>l.ensureSubscribed(o,!0)),Dt(),j(),Rt(),be(),l.ensureSubscribed(o,!0),document.addEventListener("click",un),document.addEventListener("keydown",ln)}),jo(()=>{$?.(),g?.(),_?.(),document.removeEventListener("click",un),document.removeEventListener("keydown",ln)}),(f,S)=>{const H=Ht("router-view");return x(),L("div",Ii,[V("header",Di,[I(E(Ue),{variant:"text",class:"shrink-0 !gap-1.5",onClick:S[0]||(S[0]=w=>Re("/"))},{default:We(()=>[I(E(G),{icon:"tabler:shield-code",class:"w-4 h-4"}),S[10]||(S[10]=V("span",{class:"text-xs font-bold tracking-wider font-mono"},"KEEPER",-1))]),_:1}),V("nav",Ri,[(x(),L(et,null,tt(v,w=>I(E(Ue),{key:w.name,variant:"text",class:Ee(["k-btn-nav relative !gap-1.5",{"k-btn-active":z.value===w.name}]),onClick:W=>Re(w.path)},{default:We(()=>[I(E(G),{icon:w.icon,class:"w-3.5 h-3.5"},null,8,["icon"]),He(" "+Q(w.label),1)]),_:2},1032,["class","onClick"])),64)),I(Fe,{icon:"tabler:eye",label:"Observe","wrap-class":"observe-dropdown-wrap",items:ve.value,open:le.value,active:Nt.value,"current-name":z.value,onToggle:S[1]||(S[1]=w=>le.value=!le.value),onNavigate:Oe},null,8,["items","open","active","current-name"]),I(Fe,{icon:"tabler:binary-tree",label:"Structure","wrap-class":"structure-dropdown-wrap",items:ge.value,open:oe.value,active:At.value,"current-name":z.value,onToggle:S[2]||(S[2]=w=>oe.value=!oe.value),onNavigate:Oe},null,8,["items","open","active","current-name"]),I(Fe,{icon:"tabler:code",label:"Develop","wrap-class":"develop-dropdown-wrap",items:ue.value,open:se.value,active:Lt.value,"current-name":z.value,onToggle:S[3]||(S[3]=w=>se.value=!se.value),onNavigate:Oe},null,8,["items","open","active","current-name"]),de.value.length?(x(),Ce(Fe,{key:0,icon:"tabler:heart-rate-monitor",label:"Status","wrap-class":"status-dropdown-wrap",items:de.value,open:ie.value,active:Et.value,"current-name":z.value,onToggle:S[4]||(S[4]=w=>ie.value=!ie.value),onNavigate:Oe},null,8,["items","open","active","current-name"])):Z("",!0),I(Fe,{icon:"tabler:settings",label:"Settings","wrap-class":"settings-dropdown-wrap",items:k,open:Y.value,active:jt.value,"current-name":z.value,onToggle:S[5]||(S[5]=w=>Y.value=!Y.value),onNavigate:Oe},null,8,["open","active","current-name"])]),V("div",Mi,[I(E(Ue),{variant:"text",class:Ee(["k-btn-icon !rounded relative",{"k-btn-active":z.value==="activity"}]),title:E(u)?"Admin activity — muted":E(i)?"Admin activity — live":"Admin activity",onClick:S[6]||(S[6]=w=>Re("/activity"))},{default:We(()=>[I(E(G),{icon:E(u)?"tabler:broadcast-off":"tabler:broadcast",class:"w-4 h-4",style:qt({color:E(i)&&!E(u)?"var(--p-primary-color)":"var(--p-text-muted-color)"})},null,8,["icon","style"]),E(i)&&!E(u)?(x(),L("span",Vi)):Z("",!0)]),_:1},8,["class","title"]),I(gi,{agents:gt.value,open:U.value,onToggle:S[7]||(S[7]=w=>U.value=!U.value),onStart:Mt},null,8,["agents","open"]),I(_i,{user:vt.value,onLogout:wo},null,8,["user"])])]),V("main",Bi,[b.value?(x(),L("div",Wi,[I(E(G),{icon:"tabler:lock",class:"w-4 h-4"}),He(" "+Q(p.value),1)])):(x(),Ce(H,{key:1}))]),I(ji,{open:ke.value,query:Te.value,results:re.value,loading:qe.value,hints:ho,"onUpdate:query":S[8]||(S[8]=w=>Te.value=w),onClose:S[9]||(S[9]=w=>ke.value=!1),onSearchInput:yo,onSelect:So,onApplyHint:_o},null,8,["open","query","results","loading"])])}}}),zi=an(Ui,[["__scopeId","data-v-77671a1e"]]),Hi="modulepreload",qi=function(e,t){return new URL(e,t).href},Vn={},A=function(t,n,o){let r=Promise.resolve();if(n&&n.length>0){let s=function(d){return Promise.all(d.map(c=>Promise.resolve(c).then(p=>({status:"fulfilled",value:p}),p=>({status:"rejected",reason:p}))))};const l=document.getElementsByTagName("link"),i=document.querySelector("meta[property=csp-nonce]"),u=i?.nonce||i?.getAttribute("nonce");r=s(n.map(d=>{if(d=qi(d,o),d in Vn)return;Vn[d]=!0;const c=d.endsWith(".css"),p=c?'[rel="stylesheet"]':"";if(!!o)for(let y=l.length-1;y>=0;y--){const g=l[y];if(g.href===d&&(!c||g.rel==="stylesheet"))return}else if(document.querySelector(`link[href="${d}"]${p}`))return;const b=document.createElement("link");if(b.rel=c?"stylesheet":Hi,c||(b.as="script"),b.crossOrigin="",b.href=d,u&&b.setAttribute("nonce",u),document.head.appendChild(b),c)return new Promise((y,g)=>{b.addEventListener("load",y),b.addEventListener("error",()=>g(new Error(`Unable to preload CSS for ${d}`)))})}))}function a(s){const l=new Event("vite:preloadError",{cancelable:!0});if(l.payload=s,window.dispatchEvent(l),!l.defaultPrevented)throw s}return r.then(s=>{for(const l of s||[])l.status==="rejected"&&a(l.reason);return t().catch(a)})};function Ki(e,t={}){const n=t.host??kt,o=t.on===void 0?Bo:t.on,r=Ro();t.initialPath&&r.replace(t.initialPath);const a=Mo({history:r,routes:e});Wo(l=>a.resolve(l));let s;return a.afterEach(l=>{const i=s;s=void 0,n.onRouteChanged(l.fullPath,i)}),o&&o("@history",({path:l,navId:i})=>{if(!l)return;i!==void 0&&(s=i);const u=l.startsWith("/")?l:`/${l}`;a.currentRoute.value.fullPath!==u&&a.push(u)}),a}Ne({name:"WippyHostRouterLink",props:{to:{type:String,required:!0}},setup(e,{slots:t}){return()=>Ye("a",{href:e.to,onClick:n=>{n.defaultPrevented||n.button!==0||n.metaKey||n.altKey||n.ctrlKey||n.shiftKey||(n.preventDefault(),kt.navigate(e.to))}},t.default?.())}});Ne({name:"WippyAutoRouterLink",props:{to:{type:[String,Object],required:!0},replace:{type:Boolean,default:!1},activeClass:{type:String,default:void 0},exactActiveClass:{type:String,default:void 0},ariaCurrentValue:{type:String,default:"page"},externalTarget:{type:String,default:"_blank"}},setup(e,{slots:t}){const n=Wn();return()=>{const o=n.resolve(e.to),r=kt.classifyLink(o.href);if(r.kind==="host-nav")return Ye("a",{href:o.href,onClick:a=>{a.defaultPrevented||a.button===0&&(a.metaKey||a.altKey||a.ctrlKey||a.shiftKey||(a.preventDefault(),kt.navigate(r.normalizedPath??r.href)))},"aria-current":e.ariaCurrentValue},t.default?.());if(r.kind==="external"){const a=e.externalTarget==="_blank";return Ye("a",{href:o.href,target:e.externalTarget||void 0,rel:a?"noopener noreferrer":void 0},t.default?.())}return r.kind==="ignore"?Ye("a",{href:o.href||"#",onClick:a=>a.preventDefault()},t.default?.()):Ye(Vo,{to:e.to,replace:e.replace,activeClass:e.activeClass,exactActiveClass:e.exactActiveClass,ariaCurrentValue:e.ariaCurrentValue},t.default?{default:a=>t.default?.(a)}:void 0)}}});const Fi=[{path:"/",name:"dashboard",component:()=>A(()=>import("./assets/dashboard-DFoEHUJf.js"),__vite__mapDeps([0,1,2,3,4,5,6,7,8]),import.meta.url)},{path:"/dataflows",name:"workflow",component:()=>A(()=>import("./assets/workflow-BnPrisCC.js"),__vite__mapDeps([9,3]),import.meta.url)},{path:"/sessions",name:"sessions",component:()=>A(()=>import("./assets/sessions-BrMpENKd.js"),__vite__mapDeps([10,11]),import.meta.url)},{path:"/session/:id",name:"session-detail",component:()=>A(()=>import("./assets/session-detail-DUwJsaap.js"),__vite__mapDeps([12,1,13,14,15]),import.meta.url)},{path:"/agents",name:"agents",component:()=>A(()=>import("./assets/agents-CuZDhj5g.js"),__vite__mapDeps([16,1,8,17,14,15,11]),import.meta.url)},{path:"/models",name:"models",component:()=>A(()=>import("./assets/models-BBt6pDU1.js"),__vite__mapDeps([18,1,8,17,14,15,11]),import.meta.url)},{path:"/tools",name:"tools",component:()=>A(()=>import("./assets/tools-page-z_6pRKtR.js"),__vite__mapDeps([19,1,8,17,14,15,11]),import.meta.url)},{path:"/traits",name:"traits",component:()=>A(()=>import("./assets/traits-CHkCFo2a.js"),__vite__mapDeps([20,1,8,17,14,15,11]),import.meta.url)},{path:"/endpoints",name:"endpoints",component:()=>A(()=>import("./assets/endpoints-Va7stiZG.js"),__vite__mapDeps([21,1,17,14,15,11]),import.meta.url)},{path:"/policies",name:"policies",component:()=>A(()=>import("./assets/policies-CiQqeOPz.js"),__vite__mapDeps([22,1,8,17,14,15,11]),import.meta.url)},{path:"/structure",name:"structure",component:()=>A(()=>import("./assets/structure-BbhYKLSH.js"),__vite__mapDeps([23,8]),import.meta.url)},{path:"/dataflow/:id",name:"dataflow-detail",component:()=>A(()=>import("./assets/dataflow-detail-BQdOHMux.js"),__vite__mapDeps([24,1,3,13,15]),import.meta.url)},{path:"/plugin/:id",name:"plugin",component:()=>A(()=>import("./assets/plugin-page-78CA4jh7.js"),__vite__mapDeps([25,26]),import.meta.url)},{path:"/logs",name:"logs",component:()=>A(()=>import("./assets/logger-CJ4vPYnn.js"),__vite__mapDeps([27,6,11]),import.meta.url)},{path:"/activity",name:"activity",component:()=>A(()=>import("./assets/activity-BTPuvvNP.js"),__vite__mapDeps([28,11]),import.meta.url)},{path:"/system",name:"system",component:()=>A(()=>import("./assets/system-Ba_7tip8.js"),__vite__mapDeps([29,2,11]),import.meta.url)},{path:"/tests",name:"tests",component:()=>A(()=>import("./assets/tests-Bnp6FmdU.js"),__vite__mapDeps([30,8]),import.meta.url)},{path:"/settings",name:"settings",component:()=>A(()=>import("./assets/settings-86u394KL.js"),__vite__mapDeps([31,11]),import.meta.url)},{path:"/settings/environment",name:"settings-environment",component:()=>A(()=>import("./assets/settings-environment-DV741d7r.js"),__vite__mapDeps([32,11]),import.meta.url)},{path:"/settings/registry",name:"settings-registry",component:()=>A(()=>import("./assets/settings-registry-CUu_UwsG.js"),__vite__mapDeps([33,11]),import.meta.url)},{path:"/settings/hub",name:"settings-hub",component:()=>A(()=>import("./assets/settings-hub-Btp-paqx.js"),__vite__mapDeps([34,1,35,13,11]),import.meta.url)},{path:"/settings/hub/:org/:name",name:"settings-hub-module",component:()=>A(()=>import("./assets/settings-hub-module-BPZ90Qdx.js"),__vite__mapDeps([36,1,35,13]),import.meta.url)},{path:"/knowledge",name:"knowledge",component:()=>A(()=>import("./assets/knowledge-CNYfWD5I.js"),__vite__mapDeps([37,7,13]),import.meta.url)},{path:"/mcp",name:"mcp",component:()=>A(()=>import("./assets/mcp-TswBPJzT.js"),[],import.meta.url)},{path:"/components",name:"components",component:()=>A(()=>import("./assets/components-CAFXWNtq.js"),__vite__mapDeps([38,13,15]),import.meta.url)},{path:"/tasks",name:"tasks",component:()=>A(()=>import("./assets/tasks-C61-GdIs.js"),__vite__mapDeps([39,4]),import.meta.url)},{path:"/tasks/:id",name:"task-detail",component:()=>A(()=>import("./assets/task-detail-CJDW_lQj.js"),__vite__mapDeps([40,1,4,13]),import.meta.url)},{path:"/changes",name:"changes",component:()=>A(()=>import("./assets/changes-TmAczQ0I.js"),__vite__mapDeps([41,1,5,26]),import.meta.url)},{path:"/changes/:id",name:"changes-detail",component:()=>A(()=>import("./assets/changes-TmAczQ0I.js"),__vite__mapDeps([41,1,5,26]),import.meta.url)},{path:"/audit",name:"audit",component:()=>A(()=>import("./assets/audit-CZqtKQmG.js"),[],import.meta.url)},{path:"/:pathMatch(.*)*",name:"not-found",redirect:"/"}];function Gi(e,t,n){return Ki(Fi,{initialPath:n,host:e,on:t})}async function Yi(){const e=await window.$W.config(),t=await window.$W.host(),n=await window.$W.api(),o=await window.$W.instance();n.interceptors.response.use(u=>u,u=>(u?.response?.status===401&&t.handleError("auth-expired",{url:u?.config?.url,method:u?.config?.method,message:u?.message}),Promise.reject(u)));let r=null;try{r=await window.$W.on()}catch{}const a=e.context?.route||"/",s=e.theming?.global?.icons??e.theming?.global?.iconSets?.custom;s&&$o({prefix:"custom",icons:s});const l=Io(zi);l.use(ko()),l.use(Fr),l.provide(co,t),l.provide(po,n),l.provide(mo,o),l.provide(fo,e),r&&l.provide(Ya,r);const i=Gi(t,o.on,a);return l.use(i),l}async function Qi(e="#app"){const t=await Yi();return t.mount(e),t}Qi();export{ps as $,Es as A,As as B,Os as C,aa as D,gs as E,M as F,us as G,ds as H,P as I,ms as J,D as K,cs as L,ur as M,as as N,vs as O,rs as P,on as Q,Ra as R,Je as S,nr as T,rr as U,lr as V,Fn as W,ss as X,dr as Y,Ft as Z,an as _,uo as a,qn as a0,lo as a1,Yn as a2,fs as a3,vn as a4,bn as a5,os as a6,ns as a7,bs as a8,ls as a9,is as aa,je as ab,fn as ac,hs as b,Ls as c,Ja as d,Ds as e,Is as f,Ps as g,js as h,Ns as i,Qa as j,_s as k,ys as l,A as m,$t as n,go as o,xs as p,Ss as q,ws as r,Ue as s,Mn as t,Za as u,ri as v,$s as w,ks as x,Ts as y,Cs as z};
