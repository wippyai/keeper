import{openBlock as r,createElementBlock as d,mergeProps as w,createElementVNode as f,renderSlot as _,createBlock as W,Teleport as qt,createCommentVNode as b,computed as Z,resolveComponent as re,resolveDirective as mt,withCtx as ne,createVNode as F,Transition as ht,withDirectives as Ce,Fragment as J,normalizeClass as ee,toDisplayString as v,resolveDynamicComponent as Ie,createTextVNode as B,renderList as ae,normalizeStyle as Vn,createSlots as Tn,defineComponent as Ke,ref as U,watch as en,onBeforeUnmount as Bn,unref as H,withKeys as at,withModifiers as Fn,useId as Mt,shallowRef as he,vModelText as At,vModelCheckbox as Rn}from"vue";import{D as He,F as ye,L as jn,G as ie,H as ze,I as Kn,U as Hn,J as Dt,K as ge,M as Nn,N as Un,O as tn,P as Wn,s as Gn,R as gt,Q as Ne,S as ve,T as nn,V as Zn,W as Yn,X as on,Y as Xn,Z as Jn,$ as Qn,a0 as qn,a1 as sn,a2 as an,a3 as Vt,a4 as Le,a5 as _e,a6 as rt,a7 as ei,a8 as ti,a9 as ni,aa as ii,ab as oi,ac as Pe,u as rn,l as si,_ as ln}from"../app.js";import{Icon as se}from"@iconify/vue";function ai(){let t=[],e=(c,p,m=999)=>{let g=s(c,p,m),h=g.value+(g.key===c?0:m)+1;return t.push({key:c,value:h}),h},n=c=>{t=t.filter(p=>p.value!==c)},i=(c,p)=>s(c).value,s=(c,p,m=0)=>[...t].reverse().find(g=>!0)||{key:c,value:m},o=c=>c&&parseInt(c.style.zIndex,10)||0;return{get:o,set:(c,p,m)=>{p&&(p.style.zIndex=String(e(c,!0,m)))},clear:c=>{c&&(n(o(c)),c.style.zIndex="")},getCurrent:c=>i(c)}}var Se=ai();function Ee(t){const e=t.response?.data;return{code:e?.code,message:e?.error||e?.message||t.message||"Request failed",details:e?.details}}function ri(){return{removed:[],kept:[],kept_under_uncertainty:[],warnings:[]}}async function li(t,e={}){const n={};e.component&&(n.component=e.component),e.entries===!1&&(n.entries=!1),e.migrations===!1&&(n.migrations=!1),e.modules===!1&&(n.modules=!1);const{data:i}=await t.get("/api/v1/keeper/hub/dependencies",{params:n});return i}function ui(t){const e=t?.warnings;return Array.isArray(e)?e.filter(n=>n&&typeof n.message=="string"):[]}async function di(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/dependencies/install",e);return n}async function ci(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/dependencies/plan",e);return n}async function pi(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/dependencies/fill-gaps",e);return n}async function Ir(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/dependencies/uninstall",e);return n}async function Or(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/dependencies/uninstall",{...e,dry_run:!0}),i=n?.preview;return i?{removed:i.removed||[],kept:i.kept||[],kept_under_uncertainty:i.kept_under_uncertainty||[],warnings:i.warnings||[]}:ri()}async function fi(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/scan",e);return n}async function kr(t,e={}){const n={};e.component&&(n.component=e.component),e.entry_ids&&e.entry_ids.length&&(n.entry_ids=e.entry_ids.join(","));const{data:i}=await t.get("/api/v1/keeper/hub/migrations",{params:n});return i}async function xr(t,e){const{data:n}=await t.post("/api/v1/keeper/hub/migrations/run",e);return n}const un="https://hub.wippy.ai/";function mi(t){const e=(t||"").trim();return/^https?:\/\/[^/]/i.test(e)?e.endsWith("/")?e:`${e}/`:un}function $r(t){try{return new URL(t).host}catch{return t}}async function zr(t){try{const{data:e}=await t.get("/api/v1/keeper/hub/registry");return mi(e?.success?e.registry:"")}catch{return un}}async function Lr(t,e={}){const n={};e.query&&(n.q=e.query),e.page&&(n.page=e.page),e.page_size&&(n.page_size=e.page_size),e.visibility&&(n.visibility=e.visibility),e.type&&(n.type=e.type),e.sort&&(n.sort=e.sort);const{data:i}=await t.get("/api/v1/keeper/hub/browse",{params:n});return i}async function _r(t,e,n={}){const i={module:e};n.page&&(i.page=n.page),n.page_size&&(i.page_size=n.page_size);const{data:s}=await t.get("/api/v1/keeper/hub/versions",{params:i});return s}async function Pr(t,e,n){const i={module:e},{data:s}=await t.get("/api/v1/keeper/hub/readme",{params:i});return s}var et={name:"TimesIcon",extends:He};function hi(t){return bi(t)||yi(t)||vi(t)||gi()}function gi(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function vi(t,e){if(t){if(typeof t=="string")return lt(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?lt(t,e):void 0}}function yi(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function bi(t){if(Array.isArray(t))return lt(t)}function lt(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}function wi(t,e,n,i,s,o){return r(),d("svg",w({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},t.pti()),hi(e[0]||(e[0]=[f("path",{d:"M8.01186 7.00933L12.27 2.75116C12.341 2.68501 12.398 2.60524 12.4375 2.51661C12.4769 2.42798 12.4982 2.3323 12.4999 2.23529C12.5016 2.13827 12.4838 2.0419 12.4474 1.95194C12.4111 1.86197 12.357 1.78024 12.2884 1.71163C12.2198 1.64302 12.138 1.58893 12.0481 1.55259C11.9581 1.51625 11.8617 1.4984 11.7647 1.50011C11.6677 1.50182 11.572 1.52306 11.4834 1.56255C11.3948 1.60204 11.315 1.65898 11.2488 1.72997L6.99067 5.98814L2.7325 1.72997C2.59553 1.60234 2.41437 1.53286 2.22718 1.53616C2.03999 1.53946 1.8614 1.61529 1.72901 1.74767C1.59663 1.88006 1.5208 2.05865 1.5175 2.24584C1.5142 2.43303 1.58368 2.61419 1.71131 2.75116L5.96948 7.00933L1.71131 11.2675C1.576 11.403 1.5 11.5866 1.5 11.7781C1.5 11.9696 1.576 12.1532 1.71131 12.2887C1.84679 12.424 2.03043 12.5 2.2219 12.5C2.41338 12.5 2.59702 12.424 2.7325 12.2887L6.99067 8.03052L11.2488 12.2887C11.3843 12.424 11.568 12.5 11.7594 12.5C11.9509 12.5 12.1346 12.424 12.27 12.2887C12.4053 12.1532 12.4813 11.9696 12.4813 11.7781C12.4813 11.5866 12.4053 11.403 12.27 11.2675L8.01186 7.00933Z",fill:"currentColor"},null,-1)])),16)}et.render=wi;var dn={name:"WindowMaximizeIcon",extends:He};function Ci(t){return ki(t)||Oi(t)||Ii(t)||Si()}function Si(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function Ii(t,e){if(t){if(typeof t=="string")return ut(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?ut(t,e):void 0}}function Oi(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function ki(t){if(Array.isArray(t))return ut(t)}function ut(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}function xi(t,e,n,i,s,o){return r(),d("svg",w({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},t.pti()),Ci(e[0]||(e[0]=[f("path",{"fill-rule":"evenodd","clip-rule":"evenodd",d:"M7 14H11.8C12.3835 14 12.9431 13.7682 13.3556 13.3556C13.7682 12.9431 14 12.3835 14 11.8V2.2C14 1.61652 13.7682 1.05694 13.3556 0.644365C12.9431 0.231785 12.3835 0 11.8 0H2.2C1.61652 0 1.05694 0.231785 0.644365 0.644365C0.231785 1.05694 0 1.61652 0 2.2V7C0 7.15913 0.063214 7.31174 0.175736 7.42426C0.288258 7.53679 0.44087 7.6 0.6 7.6C0.75913 7.6 0.911742 7.53679 1.02426 7.42426C1.13679 7.31174 1.2 7.15913 1.2 7V2.2C1.2 1.93478 1.30536 1.68043 1.49289 1.49289C1.68043 1.30536 1.93478 1.2 2.2 1.2H11.8C12.0652 1.2 12.3196 1.30536 12.5071 1.49289C12.6946 1.68043 12.8 1.93478 12.8 2.2V11.8C12.8 12.0652 12.6946 12.3196 12.5071 12.5071C12.3196 12.6946 12.0652 12.8 11.8 12.8H7C6.84087 12.8 6.68826 12.8632 6.57574 12.9757C6.46321 13.0883 6.4 13.2409 6.4 13.4C6.4 13.5591 6.46321 13.7117 6.57574 13.8243C6.68826 13.9368 6.84087 14 7 14ZM9.77805 7.42192C9.89013 7.534 10.0415 7.59788 10.2 7.59995C10.3585 7.59788 10.5099 7.534 10.622 7.42192C10.7341 7.30985 10.798 7.15844 10.8 6.99995V3.94242C10.8066 3.90505 10.8096 3.86689 10.8089 3.82843C10.8079 3.77159 10.7988 3.7157 10.7824 3.6623C10.756 3.55552 10.701 3.45698 10.622 3.37798C10.5099 3.2659 10.3585 3.20202 10.2 3.19995H7.00002C6.84089 3.19995 6.68828 3.26317 6.57576 3.37569C6.46324 3.48821 6.40002 3.64082 6.40002 3.79995C6.40002 3.95908 6.46324 4.11169 6.57576 4.22422C6.68828 4.33674 6.84089 4.39995 7.00002 4.39995H8.80006L6.19997 7.00005C6.10158 7.11005 6.04718 7.25246 6.04718 7.40005C6.04718 7.54763 6.10158 7.69004 6.19997 7.80005C6.30202 7.91645 6.44561 7.98824 6.59997 8.00005C6.75432 7.98824 6.89791 7.91645 6.99997 7.80005L9.60002 5.26841V6.99995C9.6021 7.15844 9.66598 7.30985 9.77805 7.42192ZM1.4 14H3.8C4.17066 13.9979 4.52553 13.8498 4.78763 13.5877C5.04973 13.3256 5.1979 12.9707 5.2 12.6V10.2C5.1979 9.82939 5.04973 9.47452 4.78763 9.21242C4.52553 8.95032 4.17066 8.80215 3.8 8.80005H1.4C1.02934 8.80215 0.674468 8.95032 0.412371 9.21242C0.150274 9.47452 0.00210008 9.82939 0 10.2V12.6C0.00210008 12.9707 0.150274 13.3256 0.412371 13.5877C0.674468 13.8498 1.02934 13.9979 1.4 14ZM1.25858 10.0586C1.29609 10.0211 1.34696 10 1.4 10H3.8C3.85304 10 3.90391 10.0211 3.94142 10.0586C3.97893 10.0961 4 10.147 4 10.2V12.6C4 12.6531 3.97893 12.704 3.94142 12.7415C3.90391 12.779 3.85304 12.8 3.8 12.8H1.4C1.34696 12.8 1.29609 12.779 1.25858 12.7415C1.22107 12.704 1.2 12.6531 1.2 12.6V10.2C1.2 10.147 1.22107 10.0961 1.25858 10.0586Z",fill:"currentColor"},null,-1)])),16)}dn.render=xi;var cn={name:"WindowMinimizeIcon",extends:He};function $i(t){return Pi(t)||_i(t)||Li(t)||zi()}function zi(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function Li(t,e){if(t){if(typeof t=="string")return dt(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?dt(t,e):void 0}}function _i(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function Pi(t){if(Array.isArray(t))return dt(t)}function dt(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}function Ei(t,e,n,i,s,o){return r(),d("svg",w({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},t.pti()),$i(e[0]||(e[0]=[f("path",{"fill-rule":"evenodd","clip-rule":"evenodd",d:"M11.8 0H2.2C1.61652 0 1.05694 0.231785 0.644365 0.644365C0.231785 1.05694 0 1.61652 0 2.2V7C0 7.15913 0.063214 7.31174 0.175736 7.42426C0.288258 7.53679 0.44087 7.6 0.6 7.6C0.75913 7.6 0.911742 7.53679 1.02426 7.42426C1.13679 7.31174 1.2 7.15913 1.2 7V2.2C1.2 1.93478 1.30536 1.68043 1.49289 1.49289C1.68043 1.30536 1.93478 1.2 2.2 1.2H11.8C12.0652 1.2 12.3196 1.30536 12.5071 1.49289C12.6946 1.68043 12.8 1.93478 12.8 2.2V11.8C12.8 12.0652 12.6946 12.3196 12.5071 12.5071C12.3196 12.6946 12.0652 12.8 11.8 12.8H7C6.84087 12.8 6.68826 12.8632 6.57574 12.9757C6.46321 13.0883 6.4 13.2409 6.4 13.4C6.4 13.5591 6.46321 13.7117 6.57574 13.8243C6.68826 13.9368 6.84087 14 7 14H11.8C12.3835 14 12.9431 13.7682 13.3556 13.3556C13.7682 12.9431 14 12.3835 14 11.8V2.2C14 1.61652 13.7682 1.05694 13.3556 0.644365C12.9431 0.231785 12.3835 0 11.8 0ZM6.368 7.952C6.44137 7.98326 6.52025 7.99958 6.6 8H9.8C9.95913 8 10.1117 7.93678 10.2243 7.82426C10.3368 7.71174 10.4 7.55913 10.4 7.4C10.4 7.24087 10.3368 7.08826 10.2243 6.97574C10.1117 6.86321 9.95913 6.8 9.8 6.8H8.048L10.624 4.224C10.73 4.11026 10.7877 3.95982 10.7849 3.80438C10.7822 3.64894 10.7192 3.50063 10.6093 3.3907C10.4994 3.28077 10.3511 3.2178 10.1956 3.21506C10.0402 3.21232 9.88974 3.27002 9.776 3.376L7.2 5.952V4.2C7.2 4.04087 7.13679 3.88826 7.02426 3.77574C6.91174 3.66321 6.75913 3.6 6.6 3.6C6.44087 3.6 6.28826 3.66321 6.17574 3.77574C6.06321 3.88826 6 4.04087 6 4.2V7.4C6.00042 7.47975 6.01674 7.55862 6.048 7.632C6.07656 7.70442 6.11971 7.7702 6.17475 7.82524C6.2298 7.88029 6.29558 7.92344 6.368 7.952ZM1.4 8.80005H3.8C4.17066 8.80215 4.52553 8.95032 4.78763 9.21242C5.04973 9.47452 5.1979 9.82939 5.2 10.2V12.6C5.1979 12.9707 5.04973 13.3256 4.78763 13.5877C4.52553 13.8498 4.17066 13.9979 3.8 14H1.4C1.02934 13.9979 0.674468 13.8498 0.412371 13.5877C0.150274 13.3256 0.00210008 12.9707 0 12.6V10.2C0.00210008 9.82939 0.150274 9.47452 0.412371 9.21242C0.674468 8.95032 1.02934 8.80215 1.4 8.80005ZM3.94142 12.7415C3.97893 12.704 4 12.6531 4 12.6V10.2C4 10.147 3.97893 10.0961 3.94142 10.0586C3.90391 10.0211 3.85304 10 3.8 10H1.4C1.34696 10 1.29609 10.0211 1.25858 10.0586C1.22107 10.0961 1.2 10.147 1.2 10.2V12.6C1.2 12.6531 1.22107 12.704 1.25858 12.7415C1.29609 12.779 1.34696 12.8 1.4 12.8H3.8C3.85304 12.8 3.90391 12.779 3.94142 12.7415Z",fill:"currentColor"},null,-1)])),16)}cn.render=Ei;var Mi=ye.extend({name:"focustrap-directive"}),Ai=Kn.extend({style:Mi});function Ae(t){"@babel/helpers - typeof";return Ae=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Ae(t)}function Tt(t,e){var n=Object.keys(t);if(Object.getOwnPropertySymbols){var i=Object.getOwnPropertySymbols(t);e&&(i=i.filter(function(s){return Object.getOwnPropertyDescriptor(t,s).enumerable})),n.push.apply(n,i)}return n}function Bt(t){for(var e=1;e<arguments.length;e++){var n=arguments[e]!=null?arguments[e]:{};e%2?Tt(Object(n),!0).forEach(function(i){Di(t,i,n[i])}):Object.getOwnPropertyDescriptors?Object.defineProperties(t,Object.getOwnPropertyDescriptors(n)):Tt(Object(n)).forEach(function(i){Object.defineProperty(t,i,Object.getOwnPropertyDescriptor(n,i))})}return t}function Di(t,e,n){return(e=Vi(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Vi(t){var e=Ti(t,"string");return Ae(e)=="symbol"?e:e+""}function Ti(t,e){if(Ae(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Ae(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var Bi=Ai.extend("focustrap",{mounted:function(e,n){var i=n.value||{},s=i.disabled;s||(this.createHiddenFocusableElements(e,n),this.bind(e,n),this.autoElementFocus(e,n)),e.setAttribute("data-pd-focustrap",!0),this.$el=e},updated:function(e,n){var i=n.value||{},s=i.disabled;s&&this.unbind(e)},unmounted:function(e){this.unbind(e)},methods:{getComputedSelector:function(e){return':not(.p-hidden-focusable):not([data-p-hidden-focusable="true"])'.concat(e??"")},bind:function(e,n){var i=this,s=n.value||{},o=s.onFocusIn,c=s.onFocusOut;e.$_pfocustrap_mutationobserver=new MutationObserver(function(p){p.forEach(function(m){if(m.type==="childList"&&!e.contains(document.activeElement)){var g=function(y){var S=Dt(y)?Dt(y,i.getComputedSelector(e.$_pfocustrap_focusableselector))?y:ze(e,i.getComputedSelector(e.$_pfocustrap_focusableselector)):ze(y);return ge(S)?S:y.nextSibling&&g(y.nextSibling)};ie(g(m.nextSibling))}})}),e.$_pfocustrap_mutationobserver.disconnect(),e.$_pfocustrap_mutationobserver.observe(e,{childList:!0}),e.$_pfocustrap_focusinlistener=function(p){return o&&o(p)},e.$_pfocustrap_focusoutlistener=function(p){return c&&c(p)},e.addEventListener("focusin",e.$_pfocustrap_focusinlistener),e.addEventListener("focusout",e.$_pfocustrap_focusoutlistener)},unbind:function(e){e.$_pfocustrap_mutationobserver&&e.$_pfocustrap_mutationobserver.disconnect(),e.$_pfocustrap_focusinlistener&&e.removeEventListener("focusin",e.$_pfocustrap_focusinlistener)&&(e.$_pfocustrap_focusinlistener=null),e.$_pfocustrap_focusoutlistener&&e.removeEventListener("focusout",e.$_pfocustrap_focusoutlistener)&&(e.$_pfocustrap_focusoutlistener=null)},autoFocus:function(e){this.autoElementFocus(this.$el,{value:Bt(Bt({},e),{},{autoFocus:!0})})},autoElementFocus:function(e,n){var i=n.value||{},s=i.autoFocusSelector,o=s===void 0?"":s,c=i.firstFocusableSelector,p=c===void 0?"":c,m=i.autoFocus,g=m===void 0?!1:m,h=ze(e,"[autofocus]".concat(this.getComputedSelector(o)));g&&!h&&(h=ze(e,this.getComputedSelector(p))),ie(h)},onFirstHiddenElementFocus:function(e){var n,i=e.currentTarget,s=e.relatedTarget,o=s===i.$_pfocustrap_lasthiddenfocusableelement||!((n=this.$el)!==null&&n!==void 0&&n.contains(s))?ze(i.parentElement,this.getComputedSelector(i.$_pfocustrap_focusableselector)):i.$_pfocustrap_lasthiddenfocusableelement;ie(o)},onLastHiddenElementFocus:function(e){var n,i=e.currentTarget,s=e.relatedTarget,o=s===i.$_pfocustrap_firsthiddenfocusableelement||!((n=this.$el)!==null&&n!==void 0&&n.contains(s))?jn(i.parentElement,this.getComputedSelector(i.$_pfocustrap_focusableselector)):i.$_pfocustrap_firsthiddenfocusableelement;ie(o)},createHiddenFocusableElements:function(e,n){var i=this,s=n.value||{},o=s.tabIndex,c=o===void 0?0:o,p=s.firstFocusableSelector,m=p===void 0?"":p,g=s.lastFocusableSelector,h=g===void 0?"":g,y=function($){return Hn("span",{class:"p-hidden-accessible p-hidden-focusable",tabIndex:c,role:"presentation","aria-hidden":!0,"data-p-hidden-accessible":!0,"data-p-hidden-focusable":!0,onFocus:$?.bind(i)})},S=y(this.onFirstHiddenElementFocus),C=y(this.onLastHiddenElementFocus);S.$_pfocustrap_lasthiddenfocusableelement=C,S.$_pfocustrap_focusableselector=m,S.setAttribute("data-pc-section","firstfocusableelement"),C.$_pfocustrap_firsthiddenfocusableelement=S,C.$_pfocustrap_focusableselector=h,C.setAttribute("data-pc-section","lastfocusableelement"),e.prepend(S),e.append(C)}}}),vt={name:"Portal",props:{appendTo:{type:[String,Object],default:"body"},disabled:{type:Boolean,default:!1}},data:function(){return{mounted:!1}},mounted:function(){this.mounted=Nn()},computed:{inline:function(){return this.disabled||this.appendTo==="self"}}};function Fi(t,e,n,i,s,o){return o.inline?_(t.$slots,"default",{key:0}):s.mounted?(r(),W(qt,{key:1,to:n.appendTo},[_(t.$slots,"default")],8,["to"])):b("",!0)}vt.render=Fi;function Ft(){Wn({variableName:tn("scrollbar.width").name})}function Rt(){Un({variableName:tn("scrollbar.width").name})}var Ri=`
    .p-dialog {
        max-height: 90%;
        transform: scale(1);
        border-radius: dt('dialog.border.radius');
        box-shadow: dt('dialog.shadow');
        background: dt('dialog.background');
        border: 1px solid dt('dialog.border.color');
        color: dt('dialog.color');
        will-change: transform;
    }

    .p-dialog-content {
        overflow-y: auto;
        padding: dt('dialog.content.padding');
        flex-grow: 1;
    }

    .p-dialog-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        flex-shrink: 0;
        padding: dt('dialog.header.padding');
    }

    .p-dialog-title {
        font-weight: dt('dialog.title.font.weight');
        font-size: dt('dialog.title.font.size');
    }

    .p-dialog-footer {
        flex-shrink: 0;
        padding: dt('dialog.footer.padding');
        display: flex;
        justify-content: flex-end;
        gap: dt('dialog.footer.gap');
    }

    .p-dialog-header-actions {
        display: flex;
        align-items: center;
        gap: dt('dialog.header.gap');
    }

    .p-dialog-top .p-dialog,
    .p-dialog-bottom .p-dialog,
    .p-dialog-left .p-dialog,
    .p-dialog-right .p-dialog,
    .p-dialog-topleft .p-dialog,
    .p-dialog-topright .p-dialog,
    .p-dialog-bottomleft .p-dialog,
    .p-dialog-bottomright .p-dialog {
        margin: 1rem;
    }

    .p-dialog-maximized {
        width: 100vw !important;
        height: 100vh !important;
        top: 0px !important;
        left: 0px !important;
        max-height: 100%;
        height: 100%;
        border-radius: 0;
    }

    .p-dialog .p-resizable-handle {
        position: absolute;
        font-size: 0.1px;
        display: block;
        cursor: se-resize;
        width: 12px;
        height: 12px;
        right: 1px;
        bottom: 1px;
    }

    .p-dialog-enter-active {
        animation: p-animate-dialog-enter 300ms cubic-bezier(.19,1,.22,1);
    }

    .p-dialog-leave-active {
        animation: p-animate-dialog-leave 300ms cubic-bezier(.19,1,.22,1);
    }

    @keyframes p-animate-dialog-enter {
        from {
            opacity: 0;
            transform: scale(0.93);
        }
    }

    @keyframes p-animate-dialog-leave {
        to {
            opacity: 0;
            transform: scale(0.93);
        }
    }
`,ji={mask:function(e){var n=e.position,i=e.modal;return{position:"fixed",height:"100%",width:"100%",left:0,top:0,display:"flex",justifyContent:n==="left"||n==="topleft"||n==="bottomleft"?"flex-start":n==="right"||n==="topright"||n==="bottomright"?"flex-end":"center",alignItems:n==="top"||n==="topleft"||n==="topright"?"flex-start":n==="bottom"||n==="bottomleft"||n==="bottomright"?"flex-end":"center",pointerEvents:i?"auto":"none"}},root:{display:"flex",flexDirection:"column",pointerEvents:"auto"}},Ki={mask:function(e){var n=e.props,i=["left","right","top","topleft","topright","bottom","bottomleft","bottomright"],s=i.find(function(o){return o===n.position});return["p-dialog-mask",{"p-overlay-mask p-overlay-mask-enter-active":n.modal},s?"p-dialog-".concat(s):""]},root:function(e){var n=e.props,i=e.instance;return["p-dialog p-component",{"p-dialog-maximized":n.maximizable&&i.maximized}]},header:"p-dialog-header",title:"p-dialog-title",headerActions:"p-dialog-header-actions",pcMaximizeButton:"p-dialog-maximize-button",pcCloseButton:"p-dialog-close-button",content:"p-dialog-content",footer:"p-dialog-footer"},Hi=ye.extend({name:"dialog",style:Ri,classes:Ki,inlineStyles:ji}),Ni={name:"BaseDialog",extends:Ne,props:{header:{type:null,default:null},footer:{type:null,default:null},visible:{type:Boolean,default:!1},modal:{type:Boolean,default:null},contentStyle:{type:null,default:null},contentClass:{type:String,default:null},contentProps:{type:null,default:null},maximizable:{type:Boolean,default:!1},dismissableMask:{type:Boolean,default:!1},closable:{type:Boolean,default:!0},closeOnEscape:{type:Boolean,default:!0},showHeader:{type:Boolean,default:!0},blockScroll:{type:Boolean,default:!1},baseZIndex:{type:Number,default:0},autoZIndex:{type:Boolean,default:!0},position:{type:String,default:"center"},breakpoints:{type:Object,default:null},draggable:{type:Boolean,default:!0},keepInViewport:{type:Boolean,default:!0},minX:{type:Number,default:0},minY:{type:Number,default:0},appendTo:{type:[String,Object],default:"body"},closeIcon:{type:String,default:void 0},maximizeIcon:{type:String,default:void 0},minimizeIcon:{type:String,default:void 0},closeButtonProps:{type:Object,default:function(){return{severity:"secondary",text:!0,rounded:!0}}},maximizeButtonProps:{type:Object,default:function(){return{severity:"secondary",text:!0,rounded:!0}}},_instance:null},style:Hi,provide:function(){return{$pcDialog:this,$parentInstance:this}}},pn={name:"Dialog",extends:Ni,inheritAttrs:!1,emits:["update:visible","show","hide","after-hide","maximize","unmaximize","dragstart","dragend"],provide:function(){var e=this;return{dialogRef:Z(function(){return e._instance})}},data:function(){return{containerVisible:this.visible,maximized:!1,focusableMax:null,focusableClose:null,target:null}},documentKeydownListener:null,container:null,mask:null,content:null,headerContainer:null,footerContainer:null,maximizableButton:null,closeButton:null,styleElement:null,dragging:null,documentDragListener:null,documentDragEndListener:null,lastPageX:null,lastPageY:null,maskMouseDownTarget:null,updated:function(){this.visible&&(this.containerVisible=this.visible)},beforeUnmount:function(){this.unbindDocumentState(),this.unbindGlobalListeners(),this.destroyStyle(),this.mask&&this.autoZIndex&&Se.clear(this.mask),this.container=null,this.mask=null},mounted:function(){this.breakpoints&&this.createStyle()},methods:{close:function(){this.$emit("update:visible",!1)},onEnter:function(){this.$emit("show"),this.target=document.activeElement,this.enableDocumentSettings(),this.bindGlobalListeners(),this.autoZIndex&&Se.set("modal",this.mask,this.baseZIndex||this.$primevue.config.zIndex.modal)},onAfterEnter:function(){this.focus()},onBeforeLeave:function(){this.modal&&!this.isUnstyled&&Jn(this.mask,"p-overlay-mask-leave-active"),this.dragging&&this.documentDragEndListener&&this.documentDragEndListener()},onLeave:function(){this.$emit("hide"),ie(this.target),this.target=null,this.focusableClose=null,this.focusableMax=null},onAfterLeave:function(){this.autoZIndex&&Se.clear(this.mask),this.containerVisible=!1,this.unbindDocumentState(),this.unbindGlobalListeners(),this.$emit("after-hide")},onMaskMouseDown:function(e){this.maskMouseDownTarget=e.target},onMaskMouseUp:function(){this.dismissableMask&&this.modal&&this.mask===this.maskMouseDownTarget&&this.close()},focus:function(){var e=function(s){return s&&s.querySelector("[autofocus]")},n=this.$slots.footer&&e(this.footerContainer);n||(n=this.$slots.header&&e(this.headerContainer),n||(n=this.$slots.default&&e(this.content),n||(this.maximizable?(this.focusableMax=!0,n=this.maximizableButton):(this.focusableClose=!0,n=this.closeButton)))),n&&ie(n,{focusVisible:!0})},maximize:function(e){this.maximized?(this.maximized=!1,this.$emit("unmaximize",e)):(this.maximized=!0,this.$emit("maximize",e)),this.modal||(this.maximized?Ft():Rt())},enableDocumentSettings:function(){(this.modal||!this.modal&&this.blockScroll||this.maximizable&&this.maximized)&&Ft()},unbindDocumentState:function(){(this.modal||!this.modal&&this.blockScroll||this.maximizable&&this.maximized)&&Rt()},onKeyDown:function(e){e.code==="Escape"&&this.closeOnEscape&&!e.isComposing&&this.close()},bindDocumentKeyDownListener:function(){this.documentKeydownListener||(this.documentKeydownListener=this.onKeyDown.bind(this),window.document.addEventListener("keydown",this.documentKeydownListener))},unbindDocumentKeyDownListener:function(){this.documentKeydownListener&&(window.document.removeEventListener("keydown",this.documentKeydownListener),this.documentKeydownListener=null)},containerRef:function(e){this.container=e},maskRef:function(e){this.mask=e},contentRef:function(e){this.content=e},headerContainerRef:function(e){this.headerContainer=e},footerContainerRef:function(e){this.footerContainer=e},maximizableRef:function(e){this.maximizableButton=e?e.$el:void 0},closeButtonRef:function(e){this.closeButton=e?e.$el:void 0},createStyle:function(){if(!this.styleElement&&!this.isUnstyled){var e;this.styleElement=document.createElement("style"),this.styleElement.type="text/css",Xn(this.styleElement,"nonce",(e=this.$primevue)===null||e===void 0||(e=e.config)===null||e===void 0||(e=e.csp)===null||e===void 0?void 0:e.nonce),document.head.appendChild(this.styleElement);var n="";for(var i in this.breakpoints)n+=`
                        @media screen and (max-width: `.concat(i,`) {
                            .p-dialog[`).concat(this.$attrSelector,`] {
                                width: `).concat(this.breakpoints[i],` !important;
                            }
                        }
                    `);this.styleElement.innerHTML=n}},destroyStyle:function(){this.styleElement&&(document.head.removeChild(this.styleElement),this.styleElement=null)},initDrag:function(e){e.target.closest("div").getAttribute("data-pc-section")!=="headeractions"&&this.draggable&&(this.dragging=!0,this.lastPageX=e.pageX,this.lastPageY=e.pageY,this.container.style.margin="0",document.body.setAttribute("data-p-unselectable-text","true"),!this.isUnstyled&&on(document.body,{"user-select":"none"}),this.$emit("dragstart",e))},bindGlobalListeners:function(){this.draggable&&(this.bindDocumentDragListener(),this.bindDocumentDragEndListener()),this.closeOnEscape&&this.bindDocumentKeyDownListener()},unbindGlobalListeners:function(){this.unbindDocumentDragListener(),this.unbindDocumentDragEndListener(),this.unbindDocumentKeyDownListener()},bindDocumentDragListener:function(){var e=this;this.documentDragListener=function(n){if(e.dragging){var i=nn(e.container),s=Zn(e.container),o=n.pageX-e.lastPageX,c=n.pageY-e.lastPageY,p=e.container.getBoundingClientRect(),m=p.left+o,g=p.top+c,h=Yn(),y=getComputedStyle(e.container),S=parseFloat(y.marginLeft),C=parseFloat(y.marginTop);e.container.style.position="fixed",e.keepInViewport?(m>=e.minX&&m+i<h.width&&(e.lastPageX=n.pageX,e.container.style.left=m-S+"px"),g>=e.minY&&g+s<h.height&&(e.lastPageY=n.pageY,e.container.style.top=g-C+"px")):(e.lastPageX=n.pageX,e.container.style.left=m-S+"px",e.lastPageY=n.pageY,e.container.style.top=g-C+"px")}},window.document.addEventListener("mousemove",this.documentDragListener)},unbindDocumentDragListener:function(){this.documentDragListener&&(window.document.removeEventListener("mousemove",this.documentDragListener),this.documentDragListener=null)},bindDocumentDragEndListener:function(){var e=this;this.documentDragEndListener=function(n){e.dragging&&(e.dragging=!1,document.body.removeAttribute("data-p-unselectable-text"),!e.isUnstyled&&(document.body.style["user-select"]=""),e.$emit("dragend",n))},window.document.addEventListener("mouseup",this.documentDragEndListener)},unbindDocumentDragEndListener:function(){this.documentDragEndListener&&(window.document.removeEventListener("mouseup",this.documentDragEndListener),this.documentDragEndListener=null)}},computed:{maximizeIconComponent:function(){return this.maximized?this.minimizeIcon?"span":"WindowMinimizeIcon":this.maximizeIcon?"span":"WindowMaximizeIcon"},ariaLabelledById:function(){return this.header!=null||this.$attrs["aria-labelledby"]!==null?this.$id+"_header":null},closeAriaLabel:function(){return this.$primevue.config.locale.aria?this.$primevue.config.locale.aria.close:void 0},dataP:function(){return ve({maximized:this.maximized,modal:this.modal})}},directives:{ripple:gt,focustrap:Bi},components:{Button:Gn,Portal:vt,WindowMinimizeIcon:cn,WindowMaximizeIcon:dn,TimesIcon:et}};function De(t){"@babel/helpers - typeof";return De=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},De(t)}function jt(t,e){var n=Object.keys(t);if(Object.getOwnPropertySymbols){var i=Object.getOwnPropertySymbols(t);e&&(i=i.filter(function(s){return Object.getOwnPropertyDescriptor(t,s).enumerable})),n.push.apply(n,i)}return n}function Kt(t){for(var e=1;e<arguments.length;e++){var n=arguments[e]!=null?arguments[e]:{};e%2?jt(Object(n),!0).forEach(function(i){Ui(t,i,n[i])}):Object.getOwnPropertyDescriptors?Object.defineProperties(t,Object.getOwnPropertyDescriptors(n)):jt(Object(n)).forEach(function(i){Object.defineProperty(t,i,Object.getOwnPropertyDescriptor(n,i))})}return t}function Ui(t,e,n){return(e=Wi(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Wi(t){var e=Gi(t,"string");return De(e)=="symbol"?e:e+""}function Gi(t,e){if(De(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(De(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var Zi=["data-p"],Yi=["aria-labelledby","aria-modal","data-p"],Xi=["id"],Ji=["data-p"];function Qi(t,e,n,i,s,o){var c=re("Button"),p=re("Portal"),m=mt("focustrap");return r(),W(p,{appendTo:t.appendTo},{default:ne(function(){return[s.containerVisible?(r(),d("div",w({key:0,ref:o.maskRef,class:t.cx("mask"),style:t.sx("mask",!0,{position:t.position,modal:t.modal}),onMousedown:e[1]||(e[1]=function(){return o.onMaskMouseDown&&o.onMaskMouseDown.apply(o,arguments)}),onMouseup:e[2]||(e[2]=function(){return o.onMaskMouseUp&&o.onMaskMouseUp.apply(o,arguments)}),"data-p":o.dataP},t.ptm("mask")),[F(ht,w({name:"p-dialog",onEnter:o.onEnter,onAfterEnter:o.onAfterEnter,onBeforeLeave:o.onBeforeLeave,onLeave:o.onLeave,onAfterLeave:o.onAfterLeave,appear:""},t.ptm("transition")),{default:ne(function(){return[t.visible?Ce((r(),d("div",w({key:0,ref:o.containerRef,class:t.cx("root"),style:t.sx("root"),role:"dialog","aria-labelledby":o.ariaLabelledById,"aria-modal":t.modal,"data-p":o.dataP},t.ptmi("root")),[t.$slots.container?_(t.$slots,"container",{key:0,closeCallback:o.close,maximizeCallback:function(h){return o.maximize(h)},initDragCallback:o.initDrag}):(r(),d(J,{key:1},[t.showHeader?(r(),d("div",w({key:0,ref:o.headerContainerRef,class:t.cx("header"),onMousedown:e[0]||(e[0]=function(){return o.initDrag&&o.initDrag.apply(o,arguments)})},t.ptm("header")),[_(t.$slots,"header",{class:ee(t.cx("title"))},function(){return[t.header?(r(),d("span",w({key:0,id:o.ariaLabelledById,class:t.cx("title")},t.ptm("title")),v(t.header),17,Xi)):b("",!0)]}),f("div",w({class:t.cx("headerActions")},t.ptm("headerActions")),[t.maximizable?_(t.$slots,"maximizebutton",{key:0,maximized:s.maximized,maximizeCallback:function(h){return o.maximize(h)}},function(){return[F(c,w({ref:o.maximizableRef,autofocus:s.focusableMax,class:t.cx("pcMaximizeButton"),onClick:o.maximize,tabindex:t.maximizable?"0":"-1",unstyled:t.unstyled},t.maximizeButtonProps,{pt:t.ptm("pcMaximizeButton"),"data-pc-group-section":"headericon"}),{icon:ne(function(g){return[_(t.$slots,"maximizeicon",{maximized:s.maximized},function(){return[(r(),W(Ie(o.maximizeIconComponent),w({class:[g.class,s.maximized?t.minimizeIcon:t.maximizeIcon]},t.ptm("pcMaximizeButton").icon),null,16,["class"]))]})]}),_:3},16,["autofocus","class","onClick","tabindex","unstyled","pt"])]}):b("",!0),t.closable?_(t.$slots,"closebutton",{key:1,closeCallback:o.close},function(){return[F(c,w({ref:o.closeButtonRef,autofocus:s.focusableClose,class:t.cx("pcCloseButton"),onClick:o.close,"aria-label":o.closeAriaLabel,unstyled:t.unstyled},t.closeButtonProps,{pt:t.ptm("pcCloseButton"),"data-pc-group-section":"headericon"}),{icon:ne(function(g){return[_(t.$slots,"closeicon",{},function(){return[(r(),W(Ie(t.closeIcon?"span":"TimesIcon"),w({class:[t.closeIcon,g.class]},t.ptm("pcCloseButton").icon),null,16,["class"]))]})]}),_:3},16,["autofocus","class","onClick","aria-label","unstyled","pt"])]}):b("",!0)],16)],16)):b("",!0),f("div",w({ref:o.contentRef,class:[t.cx("content"),t.contentClass],style:t.contentStyle,"data-p":o.dataP},Kt(Kt({},t.contentProps),t.ptm("content"))),[_(t.$slots,"default")],16,Ji),t.footer||t.$slots.footer?(r(),d("div",w({key:1,ref:o.footerContainerRef,class:t.cx("footer")},t.ptm("footer")),[_(t.$slots,"footer",{},function(){return[B(v(t.footer),1)]})],16)):b("",!0)],64))],16,Yi)),[[m,{disabled:!t.modal}]]):b("",!0)]}),_:3},16,["onEnter","onAfterEnter","onBeforeLeave","onLeave","onAfterLeave"])],16,Zi)):b("",!0)]}),_:3},8,["appendTo"])}pn.render=Qi;function Ve(t){"@babel/helpers - typeof";return Ve=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Ve(t)}function qi(t,e){if(!(t instanceof e))throw new TypeError("Cannot call a class as a function")}function eo(t,e){for(var n=0;n<e.length;n++){var i=e[n];i.enumerable=i.enumerable||!1,i.configurable=!0,"value"in i&&(i.writable=!0),Object.defineProperty(t,no(i.key),i)}}function to(t,e,n){return e&&eo(t.prototype,e),Object.defineProperty(t,"prototype",{writable:!1}),t}function no(t){var e=io(t,"string");return Ve(e)=="symbol"?e:e+""}function io(t,e){if(Ve(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Ve(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return String(t)}var oo=(function(){function t(e){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:function(){};qi(this,t),this.element=e,this.listener=n}return to(t,[{key:"bindScrollListener",value:function(){this.scrollableParents=Qn(this.element);for(var n=0;n<this.scrollableParents.length;n++)this.scrollableParents[n].addEventListener("scroll",this.listener)}},{key:"unbindScrollListener",value:function(){if(this.scrollableParents)for(var n=0;n<this.scrollableParents.length;n++)this.scrollableParents[n].removeEventListener("scroll",this.listener)}},{key:"destroy",value:function(){this.unbindScrollListener(),this.element=null,this.listener=null,this.scrollableParents=null}}])})(),fn={name:"ChevronDownIcon",extends:He};function so(t){return uo(t)||lo(t)||ro(t)||ao()}function ao(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function ro(t,e){if(t){if(typeof t=="string")return ct(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?ct(t,e):void 0}}function lo(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function uo(t){if(Array.isArray(t))return ct(t)}function ct(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}function co(t,e,n,i,s,o){return r(),d("svg",w({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},t.pti()),so(e[0]||(e[0]=[f("path",{d:"M7.01744 10.398C6.91269 10.3985 6.8089 10.378 6.71215 10.3379C6.61541 10.2977 6.52766 10.2386 6.45405 10.1641L1.13907 4.84913C1.03306 4.69404 0.985221 4.5065 1.00399 4.31958C1.02276 4.13266 1.10693 3.95838 1.24166 3.82747C1.37639 3.69655 1.55301 3.61742 1.74039 3.60402C1.92777 3.59062 2.11386 3.64382 2.26584 3.75424L7.01744 8.47394L11.769 3.75424C11.9189 3.65709 12.097 3.61306 12.2748 3.62921C12.4527 3.64535 12.6199 3.72073 12.7498 3.84328C12.8797 3.96582 12.9647 4.12842 12.9912 4.30502C13.0177 4.48162 12.9841 4.662 12.8958 4.81724L7.58083 10.1322C7.50996 10.2125 7.42344 10.2775 7.32656 10.3232C7.22968 10.3689 7.12449 10.3944 7.01744 10.398Z",fill:"currentColor"},null,-1)])),16)}fn.render=co;var mn={name:"TimesCircleIcon",extends:He};function po(t){return go(t)||ho(t)||mo(t)||fo()}function fo(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function mo(t,e){if(t){if(typeof t=="string")return pt(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?pt(t,e):void 0}}function ho(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function go(t){if(Array.isArray(t))return pt(t)}function pt(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}function vo(t,e,n,i,s,o){return r(),d("svg",w({width:"14",height:"14",viewBox:"0 0 14 14",fill:"none",xmlns:"http://www.w3.org/2000/svg"},t.pti()),po(e[0]||(e[0]=[f("path",{"fill-rule":"evenodd","clip-rule":"evenodd",d:"M7 14C5.61553 14 4.26215 13.5895 3.11101 12.8203C1.95987 12.0511 1.06266 10.9579 0.532846 9.67879C0.00303296 8.3997 -0.13559 6.99224 0.134506 5.63437C0.404603 4.2765 1.07129 3.02922 2.05026 2.05026C3.02922 1.07129 4.2765 0.404603 5.63437 0.134506C6.99224 -0.13559 8.3997 0.00303296 9.67879 0.532846C10.9579 1.06266 12.0511 1.95987 12.8203 3.11101C13.5895 4.26215 14 5.61553 14 7C14 8.85652 13.2625 10.637 11.9497 11.9497C10.637 13.2625 8.85652 14 7 14ZM7 1.16667C5.84628 1.16667 4.71846 1.50879 3.75918 2.14976C2.79989 2.79074 2.05222 3.70178 1.61071 4.76768C1.16919 5.83358 1.05367 7.00647 1.27876 8.13803C1.50384 9.26958 2.05941 10.309 2.87521 11.1248C3.69102 11.9406 4.73042 12.4962 5.86198 12.7212C6.99353 12.9463 8.16642 12.8308 9.23232 12.3893C10.2982 11.9478 11.2093 11.2001 11.8502 10.2408C12.4912 9.28154 12.8333 8.15373 12.8333 7C12.8333 5.45291 12.2188 3.96918 11.1248 2.87521C10.0308 1.78125 8.5471 1.16667 7 1.16667ZM4.66662 9.91668C4.58998 9.91704 4.51404 9.90209 4.44325 9.87271C4.37246 9.84333 4.30826 9.8001 4.2544 9.74557C4.14516 9.6362 4.0838 9.48793 4.0838 9.33335C4.0838 9.17876 4.14516 9.0305 4.2544 8.92113L6.17553 7L4.25443 5.07891C4.15139 4.96832 4.09529 4.82207 4.09796 4.67094C4.10063 4.51982 4.16185 4.37563 4.26872 4.26876C4.3756 4.16188 4.51979 4.10066 4.67091 4.09799C4.82204 4.09532 4.96829 4.15142 5.07887 4.25446L6.99997 6.17556L8.92106 4.25446C9.03164 4.15142 9.1779 4.09532 9.32903 4.09799C9.48015 4.10066 9.62434 4.16188 9.73121 4.26876C9.83809 4.37563 9.89931 4.51982 9.90198 4.67094C9.90464 4.82207 9.84855 4.96832 9.74551 5.07891L7.82441 7L9.74554 8.92113C9.85478 9.0305 9.91614 9.17876 9.91614 9.33335C9.91614 9.48793 9.85478 9.6362 9.74554 9.74557C9.69168 9.8001 9.62748 9.84333 9.55669 9.87271C9.4859 9.90209 9.40996 9.91704 9.33332 9.91668C9.25668 9.91704 9.18073 9.90209 9.10995 9.87271C9.03916 9.84333 8.97495 9.8001 8.9211 9.74557L6.99997 7.82444L5.07884 9.74557C5.02499 9.8001 4.96078 9.84333 4.88999 9.87271C4.81921 9.90209 4.74326 9.91704 4.66662 9.91668Z",fill:"currentColor"},null,-1)])),16)}mn.render=vo;var yo=`
    .p-chip {
        display: inline-flex;
        align-items: center;
        background: dt('chip.background');
        color: dt('chip.color');
        border-radius: dt('chip.border.radius');
        padding-block: dt('chip.padding.y');
        padding-inline: dt('chip.padding.x');
        gap: dt('chip.gap');
    }

    .p-chip-icon {
        color: dt('chip.icon.color');
        font-size: dt('chip.icon.size');
        width: dt('chip.icon.size');
        height: dt('chip.icon.size');
    }

    .p-chip-image {
        border-radius: 50%;
        width: dt('chip.image.width');
        height: dt('chip.image.height');
        margin-inline-start: calc(-1 * dt('chip.padding.y'));
    }

    .p-chip:has(.p-chip-remove-icon) {
        padding-inline-end: dt('chip.padding.y');
    }

    .p-chip:has(.p-chip-image) {
        padding-block-start: calc(dt('chip.padding.y') / 2);
        padding-block-end: calc(dt('chip.padding.y') / 2);
    }

    .p-chip-remove-icon {
        cursor: pointer;
        font-size: dt('chip.remove.icon.size');
        width: dt('chip.remove.icon.size');
        height: dt('chip.remove.icon.size');
        color: dt('chip.remove.icon.color');
        border-radius: 50%;
        transition:
            outline-color dt('chip.transition.duration'),
            box-shadow dt('chip.transition.duration');
        outline-color: transparent;
    }

    .p-chip-remove-icon:focus-visible {
        box-shadow: dt('chip.remove.icon.focus.ring.shadow');
        outline: dt('chip.remove.icon.focus.ring.width') dt('chip.remove.icon.focus.ring.style') dt('chip.remove.icon.focus.ring.color');
        outline-offset: dt('chip.remove.icon.focus.ring.offset');
    }
`,bo={root:"p-chip p-component",image:"p-chip-image",icon:"p-chip-icon",label:"p-chip-label",removeIcon:"p-chip-remove-icon"},wo=ye.extend({name:"chip",style:yo,classes:bo}),Co={name:"BaseChip",extends:Ne,props:{label:{type:[String,Number],default:null},icon:{type:String,default:null},image:{type:String,default:null},removable:{type:Boolean,default:!1},removeIcon:{type:String,default:void 0}},style:wo,provide:function(){return{$pcChip:this,$parentInstance:this}}},hn={name:"Chip",extends:Co,inheritAttrs:!1,emits:["remove"],data:function(){return{visible:!0}},methods:{onKeydown:function(e){(e.key==="Enter"||e.key==="Backspace")&&this.close(e)},close:function(e){this.visible=!1,this.$emit("remove",e)}},computed:{dataP:function(){return ve({removable:this.removable})}},components:{TimesCircleIcon:mn}},So=["aria-label","data-p"],Io=["src"];function Oo(t,e,n,i,s,o){return s.visible?(r(),d("div",w({key:0,class:t.cx("root"),"aria-label":t.label},t.ptmi("root"),{"data-p":o.dataP}),[_(t.$slots,"default",{},function(){return[t.image?(r(),d("img",w({key:0,src:t.image},t.ptm("image"),{class:t.cx("image")}),null,16,Io)):t.$slots.icon?(r(),W(Ie(t.$slots.icon),w({key:1,class:t.cx("icon")},t.ptm("icon")),null,16,["class"])):t.icon?(r(),d("span",w({key:2,class:[t.cx("icon"),t.icon]},t.ptm("icon")),null,16)):b("",!0),t.label!==null?(r(),d("div",w({key:3,class:t.cx("label")},t.ptm("label")),v(t.label),17)):b("",!0)]}),t.removable?_(t.$slots,"removeicon",{key:0,removeCallback:o.close,keydownCallback:o.onKeydown},function(){return[(r(),W(Ie(t.removeIcon?"span":"TimesCircleIcon"),w({class:[t.cx("removeIcon"),t.removeIcon],onClick:o.close,onKeydown:o.onKeydown},t.ptm("removeIcon")),null,16,["class","onClick","onKeydown"]))]}):b("",!0)],16,So)):b("",!0)}hn.render=Oo;var ko={name:"BaseEditableHolder",extends:Ne,emits:["update:modelValue","value-change"],props:{modelValue:{type:null,default:void 0},defaultValue:{type:null,default:void 0},name:{type:String,default:void 0},invalid:{type:Boolean,default:void 0},disabled:{type:Boolean,default:!1},formControl:{type:Object,default:void 0}},inject:{$parentInstance:{default:void 0},$pcForm:{default:void 0},$pcFormField:{default:void 0}},data:function(){return{d_value:this.defaultValue!==void 0?this.defaultValue:this.modelValue}},watch:{modelValue:{deep:!0,handler:function(e){this.d_value=e}},defaultValue:function(e){this.d_value=e},$formName:{immediate:!0,handler:function(e){var n,i;this.formField=((n=this.$pcForm)===null||n===void 0||(i=n.register)===null||i===void 0?void 0:i.call(n,e,this.$formControl))||{}}},$formControl:{immediate:!0,handler:function(e){var n,i;this.formField=((n=this.$pcForm)===null||n===void 0||(i=n.register)===null||i===void 0?void 0:i.call(n,this.$formName,e))||{}}},$formDefaultValue:{immediate:!0,handler:function(e){this.d_value!==e&&(this.d_value=e)}},$formValue:{immediate:!1,handler:function(e){var n;(n=this.$pcForm)!==null&&n!==void 0&&n.getFieldState(this.$formName)&&e!==this.d_value&&(this.d_value=e)}}},formField:{},methods:{writeValue:function(e,n){var i,s;this.controlled&&(this.d_value=e,this.$emit("update:modelValue",e)),this.$emit("value-change",e),(i=(s=this.formField).onChange)===null||i===void 0||i.call(s,{originalEvent:n,value:e})},findNonEmpty:function(){for(var e=arguments.length,n=new Array(e),i=0;i<e;i++)n[i]=arguments[i];return n.find(ge)}},computed:{$filled:function(){return ge(this.d_value)},$invalid:function(){var e,n;return!this.$formNovalidate&&this.findNonEmpty(this.invalid,(e=this.$pcFormField)===null||e===void 0||(e=e.$field)===null||e===void 0?void 0:e.invalid,(n=this.$pcForm)===null||n===void 0||(n=n.getFieldState(this.$formName))===null||n===void 0?void 0:n.invalid)},$formName:function(){var e;return this.$formNovalidate?void 0:this.name||((e=this.$formControl)===null||e===void 0?void 0:e.name)},$formControl:function(){var e;return this.formControl||((e=this.$pcFormField)===null||e===void 0?void 0:e.formControl)},$formNovalidate:function(){var e;return(e=this.$formControl)===null||e===void 0?void 0:e.novalidate},$formDefaultValue:function(){var e,n;return this.findNonEmpty(this.d_value,(e=this.$pcFormField)===null||e===void 0?void 0:e.initialValue,(n=this.$pcForm)===null||n===void 0||(n=n.initialValues)===null||n===void 0?void 0:n[this.$formName])},$formValue:function(){var e,n;return this.findNonEmpty((e=this.$pcFormField)===null||e===void 0||(e=e.$field)===null||e===void 0?void 0:e.value,(n=this.$pcForm)===null||n===void 0||(n=n.getFieldState(this.$formName))===null||n===void 0?void 0:n.value)},controlled:function(){return this.$inProps.hasOwnProperty("modelValue")||!this.$inProps.hasOwnProperty("modelValue")&&!this.$inProps.hasOwnProperty("defaultValue")},filled:function(){return this.$filled}}},gn={name:"BaseInput",extends:ko,props:{size:{type:String,default:null},fluid:{type:Boolean,default:null},variant:{type:String,default:null}},inject:{$parentInstance:{default:void 0},$pcFluid:{default:void 0}},computed:{$variant:function(){var e;return(e=this.variant)!==null&&e!==void 0?e:this.$primevue.config.inputStyle||this.$primevue.config.inputVariant},$fluid:function(){var e;return(e=this.fluid)!==null&&e!==void 0?e:!!this.$pcFluid},hasFluid:function(){return this.$fluid}}},xo=`
    .p-inputtext {
        font-family: inherit;
        font-feature-settings: inherit;
        font-size: 1rem;
        color: dt('inputtext.color');
        background: dt('inputtext.background');
        padding-block: dt('inputtext.padding.y');
        padding-inline: dt('inputtext.padding.x');
        border: 1px solid dt('inputtext.border.color');
        transition:
            background dt('inputtext.transition.duration'),
            color dt('inputtext.transition.duration'),
            border-color dt('inputtext.transition.duration'),
            outline-color dt('inputtext.transition.duration'),
            box-shadow dt('inputtext.transition.duration');
        appearance: none;
        border-radius: dt('inputtext.border.radius');
        outline-color: transparent;
        box-shadow: dt('inputtext.shadow');
    }

    .p-inputtext:enabled:hover {
        border-color: dt('inputtext.hover.border.color');
    }

    .p-inputtext:enabled:focus {
        border-color: dt('inputtext.focus.border.color');
        box-shadow: dt('inputtext.focus.ring.shadow');
        outline: dt('inputtext.focus.ring.width') dt('inputtext.focus.ring.style') dt('inputtext.focus.ring.color');
        outline-offset: dt('inputtext.focus.ring.offset');
    }

    .p-inputtext.p-invalid {
        border-color: dt('inputtext.invalid.border.color');
    }

    .p-inputtext.p-variant-filled {
        background: dt('inputtext.filled.background');
    }

    .p-inputtext.p-variant-filled:enabled:hover {
        background: dt('inputtext.filled.hover.background');
    }

    .p-inputtext.p-variant-filled:enabled:focus {
        background: dt('inputtext.filled.focus.background');
    }

    .p-inputtext:disabled {
        opacity: 1;
        background: dt('inputtext.disabled.background');
        color: dt('inputtext.disabled.color');
    }

    .p-inputtext::placeholder {
        color: dt('inputtext.placeholder.color');
    }

    .p-inputtext.p-invalid::placeholder {
        color: dt('inputtext.invalid.placeholder.color');
    }

    .p-inputtext-sm {
        font-size: dt('inputtext.sm.font.size');
        padding-block: dt('inputtext.sm.padding.y');
        padding-inline: dt('inputtext.sm.padding.x');
    }

    .p-inputtext-lg {
        font-size: dt('inputtext.lg.font.size');
        padding-block: dt('inputtext.lg.padding.y');
        padding-inline: dt('inputtext.lg.padding.x');
    }

    .p-inputtext-fluid {
        width: 100%;
    }
`,$o={root:function(e){var n=e.instance,i=e.props;return["p-inputtext p-component",{"p-filled":n.$filled,"p-inputtext-sm p-inputfield-sm":i.size==="small","p-inputtext-lg p-inputfield-lg":i.size==="large","p-invalid":n.$invalid,"p-variant-filled":n.$variant==="filled","p-inputtext-fluid":n.$fluid}]}},zo=ye.extend({name:"inputtext",style:xo,classes:$o}),Lo={name:"BaseInputText",extends:gn,style:zo,provide:function(){return{$pcInputText:this,$parentInstance:this}}};function Te(t){"@babel/helpers - typeof";return Te=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Te(t)}function _o(t,e,n){return(e=Po(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Po(t){var e=Eo(t,"string");return Te(e)=="symbol"?e:e+""}function Eo(t,e){if(Te(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Te(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var yt={name:"InputText",extends:Lo,inheritAttrs:!1,methods:{onInput:function(e){this.writeValue(e.target.value,e)}},computed:{attrs:function(){return w(this.ptmi("root",{context:{filled:this.$filled,disabled:this.disabled}}),this.formField)},dataP:function(){return ve(_o({invalid:this.$invalid,fluid:this.$fluid,filled:this.$variant==="filled"},this.size,this.size))}}},Mo=["value","name","disabled","aria-invalid","data-p"];function Ao(t,e,n,i,s,o){return r(),d("input",w({type:"text",class:t.cx("root"),value:t.d_value,name:t.name,disabled:t.disabled,"aria-invalid":t.$invalid||void 0,"data-p":o.dataP,onInput:e[0]||(e[0]=function(){return o.onInput&&o.onInput.apply(o,arguments)})},o.attrs),null,16,Mo)}yt.render=Ao;var Do=qn(),Vo=`
    .p-virtualscroller-loader {
        background: dt('virtualscroller.loader.mask.background');
        color: dt('virtualscroller.loader.mask.color');
    }

    .p-virtualscroller-loading-icon {
        font-size: dt('virtualscroller.loader.icon.size');
        width: dt('virtualscroller.loader.icon.size');
        height: dt('virtualscroller.loader.icon.size');
    }
`,To=`
.p-virtualscroller {
    position: relative;
    overflow: auto;
    contain: strict;
    transform: translateZ(0);
    will-change: scroll-position;
    outline: 0 none;
}

.p-virtualscroller-content {
    position: absolute;
    top: 0;
    left: 0;
    min-height: 100%;
    min-width: 100%;
    will-change: transform;
}

.p-virtualscroller-spacer {
    position: absolute;
    top: 0;
    left: 0;
    height: 1px;
    width: 1px;
    transform-origin: 0 0;
    pointer-events: none;
}

.p-virtualscroller-loader {
    position: sticky;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
}

.p-virtualscroller-loader-mask {
    display: flex;
    align-items: center;
    justify-content: center;
}

.p-virtualscroller-horizontal > .p-virtualscroller-content {
    display: flex;
}

.p-virtualscroller-inline .p-virtualscroller-content {
    position: static;
}

.p-virtualscroller .p-virtualscroller-loading {
    transform: none !important;
    min-height: 0;
    position: sticky;
    inset-block-start: 0;
    inset-inline-start: 0;
}
`,Ht=ye.extend({name:"virtualscroller",css:To,style:Vo}),Bo={name:"BaseVirtualScroller",extends:Ne,props:{id:{type:String,default:null},style:null,class:null,items:{type:Array,default:null},itemSize:{type:[Number,Array],default:0},scrollHeight:null,scrollWidth:null,orientation:{type:String,default:"vertical"},numToleratedItems:{type:Number,default:null},delay:{type:Number,default:0},resizeDelay:{type:Number,default:10},lazy:{type:Boolean,default:!1},disabled:{type:Boolean,default:!1},loaderDisabled:{type:Boolean,default:!1},columns:{type:Array,default:null},loading:{type:Boolean,default:!1},showSpacer:{type:Boolean,default:!0},showLoader:{type:Boolean,default:!1},tabindex:{type:Number,default:0},inline:{type:Boolean,default:!1},step:{type:Number,default:0},appendOnly:{type:Boolean,default:!1},autoSize:{type:Boolean,default:!1}},style:Ht,provide:function(){return{$pcVirtualScroller:this,$parentInstance:this}},beforeMount:function(){var e;Ht.loadCSS({nonce:(e=this.$primevueConfig)===null||e===void 0||(e=e.csp)===null||e===void 0?void 0:e.nonce})}};function Be(t){"@babel/helpers - typeof";return Be=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Be(t)}function Nt(t,e){var n=Object.keys(t);if(Object.getOwnPropertySymbols){var i=Object.getOwnPropertySymbols(t);e&&(i=i.filter(function(s){return Object.getOwnPropertyDescriptor(t,s).enumerable})),n.push.apply(n,i)}return n}function Me(t){for(var e=1;e<arguments.length;e++){var n=arguments[e]!=null?arguments[e]:{};e%2?Nt(Object(n),!0).forEach(function(i){vn(t,i,n[i])}):Object.getOwnPropertyDescriptors?Object.defineProperties(t,Object.getOwnPropertyDescriptors(n)):Nt(Object(n)).forEach(function(i){Object.defineProperty(t,i,Object.getOwnPropertyDescriptor(n,i))})}return t}function vn(t,e,n){return(e=Fo(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Fo(t){var e=Ro(t,"string");return Be(e)=="symbol"?e:e+""}function Ro(t,e){if(Be(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Be(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var yn={name:"VirtualScroller",extends:Bo,inheritAttrs:!1,emits:["update:numToleratedItems","scroll","scroll-index-change","lazy-load"],data:function(){var e=this.isBoth();return{first:e?{rows:0,cols:0}:0,last:e?{rows:0,cols:0}:0,page:e?{rows:0,cols:0}:0,numItemsInViewport:e?{rows:0,cols:0}:0,lastScrollPos:e?{top:0,left:0}:0,d_numToleratedItems:this.numToleratedItems,d_loading:this.loading,loaderArr:[],spacerStyle:{},contentStyle:{}}},element:null,content:null,lastScrollPos:null,scrollTimeout:null,resizeTimeout:null,defaultWidth:0,defaultHeight:0,defaultContentWidth:0,defaultContentHeight:0,isRangeChanged:!1,lazyLoadState:{},resizeListener:null,resizeObserver:null,initialized:!1,watch:{numToleratedItems:function(e){this.d_numToleratedItems=e},loading:function(e,n){this.lazy&&e!==n&&e!==this.d_loading&&(this.d_loading=e)},items:{handler:function(e,n){(!n||n.length!==(e||[]).length)&&(this.init(),this.calculateAutoSize())},deep:!0},itemSize:function(){this.init(),this.calculateAutoSize()},orientation:function(){this.lastScrollPos=this.isBoth()?{top:0,left:0}:0},scrollHeight:function(){this.init(),this.calculateAutoSize()},scrollWidth:function(){this.init(),this.calculateAutoSize()}},mounted:function(){this.viewInit(),this.lastScrollPos=this.isBoth()?{top:0,left:0}:0,this.lazyLoadState=this.lazyLoadState||{}},updated:function(){!this.initialized&&this.viewInit()},unmounted:function(){this.unbindResizeListener(),this.initialized=!1},methods:{viewInit:function(){Vt(this.element)&&(this.setContentEl(this.content),this.init(),this.calculateAutoSize(),this.defaultWidth=Le(this.element),this.defaultHeight=_e(this.element),this.defaultContentWidth=Le(this.content),this.defaultContentHeight=_e(this.content),this.initialized=!0),this.element&&this.bindResizeListener()},init:function(){this.disabled||(this.setSize(),this.calculateOptions(),this.setSpacerSize())},isVertical:function(){return this.orientation==="vertical"},isHorizontal:function(){return this.orientation==="horizontal"},isBoth:function(){return this.orientation==="both"},scrollTo:function(e){this.element&&this.element.scrollTo(e)},scrollToIndex:function(e){var n=this,i=arguments.length>1&&arguments[1]!==void 0?arguments[1]:"auto",s=this.isBoth(),o=this.isHorizontal(),c=s?e.every(function(x){return x>-1}):e>-1;if(c){var p=this.first,m=this.element,g=m.scrollTop,h=g===void 0?0:g,y=m.scrollLeft,S=y===void 0?0:y,C=this.calculateNumItems(),I=C.numToleratedItems,$=this.getContentPosition(),P=this.itemSize,A=function(){var V=arguments.length>0&&arguments[0]!==void 0?arguments[0]:0,G=arguments.length>1?arguments[1]:void 0;return V<=G?0:V},E=function(V,G,R){return V*G+R},N=function(){var V=arguments.length>0&&arguments[0]!==void 0?arguments[0]:0,G=arguments.length>1&&arguments[1]!==void 0?arguments[1]:0;return n.scrollTo({left:V,top:G,behavior:i})},O=s?{rows:0,cols:0}:0,D=!1,L=!1;s?(O={rows:A(e[0],I[0]),cols:A(e[1],I[1])},N(E(O.cols,P[1],$.left),E(O.rows,P[0],$.top)),L=this.lastScrollPos.top!==h||this.lastScrollPos.left!==S,D=O.rows!==p.rows||O.cols!==p.cols):(O=A(e,I),o?N(E(O,P,$.left),h):N(S,E(O,P,$.top)),L=this.lastScrollPos!==(o?S:h),D=O!==p),this.isRangeChanged=D,L&&(this.first=O)}},scrollInView:function(e,n){var i=this,s=arguments.length>2&&arguments[2]!==void 0?arguments[2]:"auto";if(n){var o=this.isBoth(),c=this.isHorizontal(),p=o?e.every(function(P){return P>-1}):e>-1;if(p){var m=this.getRenderedRange(),g=m.first,h=m.viewport,y=function(){var A=arguments.length>0&&arguments[0]!==void 0?arguments[0]:0,E=arguments.length>1&&arguments[1]!==void 0?arguments[1]:0;return i.scrollTo({left:A,top:E,behavior:s})},S=n==="to-start",C=n==="to-end";if(S){if(o)h.first.rows-g.rows>e[0]?y(h.first.cols*this.itemSize[1],(h.first.rows-1)*this.itemSize[0]):h.first.cols-g.cols>e[1]&&y((h.first.cols-1)*this.itemSize[1],h.first.rows*this.itemSize[0]);else if(h.first-g>e){var I=(h.first-1)*this.itemSize;c?y(I,0):y(0,I)}}else if(C){if(o)h.last.rows-g.rows<=e[0]+1?y(h.first.cols*this.itemSize[1],(h.first.rows+1)*this.itemSize[0]):h.last.cols-g.cols<=e[1]+1&&y((h.first.cols+1)*this.itemSize[1],h.first.rows*this.itemSize[0]);else if(h.last-g<=e+1){var $=(h.first+1)*this.itemSize;c?y($,0):y(0,$)}}}}else this.scrollToIndex(e,s)},getRenderedRange:function(){var e=function(y,S){return Math.floor(y/(S||y))},n=this.first,i=0;if(this.element){var s=this.isBoth(),o=this.isHorizontal(),c=this.element,p=c.scrollTop,m=c.scrollLeft;if(s)n={rows:e(p,this.itemSize[0]),cols:e(m,this.itemSize[1])},i={rows:n.rows+this.numItemsInViewport.rows,cols:n.cols+this.numItemsInViewport.cols};else{var g=o?m:p;n=e(g,this.itemSize),i=n+this.numItemsInViewport}}return{first:this.first,last:this.last,viewport:{first:n,last:i}}},calculateNumItems:function(){var e=this.isBoth(),n=this.isHorizontal(),i=this.itemSize,s=this.getContentPosition(),o=this.element?this.element.offsetWidth-s.left:0,c=this.element?this.element.offsetHeight-s.top:0,p=function(S,C){return Math.ceil(S/(C||S))},m=function(S){return Math.ceil(S/2)},g=e?{rows:p(c,i[0]),cols:p(o,i[1])}:p(n?o:c,i),h=this.d_numToleratedItems||(e?[m(g.rows),m(g.cols)]:m(g));return{numItemsInViewport:g,numToleratedItems:h}},calculateOptions:function(){var e=this,n=this.isBoth(),i=this.first,s=this.calculateNumItems(),o=s.numItemsInViewport,c=s.numToleratedItems,p=function(h,y,S){var C=arguments.length>3&&arguments[3]!==void 0?arguments[3]:!1;return e.getLast(h+y+(h<S?2:3)*S,C)},m=n?{rows:p(i.rows,o.rows,c[0]),cols:p(i.cols,o.cols,c[1],!0)}:p(i,o,c);this.last=m,this.numItemsInViewport=o,this.d_numToleratedItems=c,this.$emit("update:numToleratedItems",this.d_numToleratedItems),this.showLoader&&(this.loaderArr=n?Array.from({length:o.rows}).map(function(){return Array.from({length:o.cols})}):Array.from({length:o})),this.lazy&&Promise.resolve().then(function(){var g;e.lazyLoadState={first:e.step?n?{rows:0,cols:i.cols}:0:i,last:Math.min(e.step?e.step:m,((g=e.items)===null||g===void 0?void 0:g.length)||0)},e.$emit("lazy-load",e.lazyLoadState)})},calculateAutoSize:function(){var e=this;this.autoSize&&!this.d_loading&&Promise.resolve().then(function(){if(e.content){var n=e.isBoth(),i=e.isHorizontal(),s=e.isVertical();e.content.style.minHeight=e.content.style.minWidth="auto",e.content.style.position="relative",e.element.style.contain="none";var o=[Le(e.element),_e(e.element)],c=o[0],p=o[1];(n||i)&&(e.element.style.width=c<e.defaultWidth?c+"px":e.scrollWidth||e.defaultWidth+"px"),(n||s)&&(e.element.style.height=p<e.defaultHeight?p+"px":e.scrollHeight||e.defaultHeight+"px"),e.content.style.minHeight=e.content.style.minWidth="",e.content.style.position="",e.element.style.contain=""}})},getLast:function(){var e,n,i=arguments.length>0&&arguments[0]!==void 0?arguments[0]:0,s=arguments.length>1?arguments[1]:void 0;return this.items?Math.min(s?((e=this.columns||this.items[0])===null||e===void 0?void 0:e.length)||0:((n=this.items)===null||n===void 0?void 0:n.length)||0,i):0},getContentPosition:function(){if(this.content){var e=getComputedStyle(this.content),n=parseFloat(e.paddingLeft)+Math.max(parseFloat(e.left)||0,0),i=parseFloat(e.paddingRight)+Math.max(parseFloat(e.right)||0,0),s=parseFloat(e.paddingTop)+Math.max(parseFloat(e.top)||0,0),o=parseFloat(e.paddingBottom)+Math.max(parseFloat(e.bottom)||0,0);return{left:n,right:i,top:s,bottom:o,x:n+i,y:s+o}}return{left:0,right:0,top:0,bottom:0,x:0,y:0}},setSize:function(){var e=this;if(this.element){var n=this.isBoth(),i=this.isHorizontal(),s=this.element.parentElement,o=this.scrollWidth||"".concat(this.element.offsetWidth||s.offsetWidth,"px"),c=this.scrollHeight||"".concat(this.element.offsetHeight||s.offsetHeight,"px"),p=function(g,h){return e.element.style[g]=h};n||i?(p("height",c),p("width",o)):p("height",c)}},setSpacerSize:function(){var e=this,n=this.items;if(n){var i=this.isBoth(),s=this.isHorizontal(),o=this.getContentPosition(),c=function(m,g,h){var y=arguments.length>3&&arguments[3]!==void 0?arguments[3]:0;return e.spacerStyle=Me(Me({},e.spacerStyle),vn({},"".concat(m),(g||[]).length*h+y+"px"))};i?(c("height",n,this.itemSize[0],o.y),c("width",this.columns||n[1],this.itemSize[1],o.x)):s?c("width",this.columns||n,this.itemSize,o.x):c("height",n,this.itemSize,o.y)}},setContentPosition:function(e){var n=this;if(this.content&&!this.appendOnly){var i=this.isBoth(),s=this.isHorizontal(),o=e?e.first:this.first,c=function(h,y){return h*y},p=function(){var h=arguments.length>0&&arguments[0]!==void 0?arguments[0]:0,y=arguments.length>1&&arguments[1]!==void 0?arguments[1]:0;return n.contentStyle=Me(Me({},n.contentStyle),{transform:"translate3d(".concat(h,"px, ").concat(y,"px, 0)")})};if(i)p(c(o.cols,this.itemSize[1]),c(o.rows,this.itemSize[0]));else{var m=c(o,this.itemSize);s?p(m,0):p(0,m)}}},onScrollPositionChange:function(e){var n=this,i=e.target,s=this.isBoth(),o=this.isHorizontal(),c=this.getContentPosition(),p=function(k,Y){return k?k>Y?k-Y:k:0},m=function(k,Y){return Math.floor(k/(Y||k))},g=function(k,Y,te,oe,j,X){return k<=j?j:X?te-oe-j:Y+j-1},h=function(k,Y,te,oe,j,X,de,tt){if(k<=X)return 0;var fe=Math.max(0,de?k<Y?te:k-X:k>Y?te:k-2*X),K=n.getLast(fe,tt);return fe>K?K-j:fe},y=function(k,Y,te,oe,j,X){var de=Y+oe+2*j;return k>=j&&(de+=j+1),n.getLast(de,X)},S=p(i.scrollTop,c.top),C=p(i.scrollLeft,c.left),I=s?{rows:0,cols:0}:0,$=this.last,P=!1,A=this.lastScrollPos;if(s){var E=this.lastScrollPos.top<=S,N=this.lastScrollPos.left<=C;if(!this.appendOnly||this.appendOnly&&(E||N)){var O={rows:m(S,this.itemSize[0]),cols:m(C,this.itemSize[1])},D={rows:g(O.rows,this.first.rows,this.last.rows,this.numItemsInViewport.rows,this.d_numToleratedItems[0],E),cols:g(O.cols,this.first.cols,this.last.cols,this.numItemsInViewport.cols,this.d_numToleratedItems[1],N)};I={rows:h(O.rows,D.rows,this.first.rows,this.last.rows,this.numItemsInViewport.rows,this.d_numToleratedItems[0],E),cols:h(O.cols,D.cols,this.first.cols,this.last.cols,this.numItemsInViewport.cols,this.d_numToleratedItems[1],N,!0)},$={rows:y(O.rows,I.rows,this.last.rows,this.numItemsInViewport.rows,this.d_numToleratedItems[0]),cols:y(O.cols,I.cols,this.last.cols,this.numItemsInViewport.cols,this.d_numToleratedItems[1],!0)},P=I.rows!==this.first.rows||$.rows!==this.last.rows||I.cols!==this.first.cols||$.cols!==this.last.cols||this.isRangeChanged,A={top:S,left:C}}}else{var L=o?C:S,x=this.lastScrollPos<=L;if(!this.appendOnly||this.appendOnly&&x){var V=m(L,this.itemSize),G=g(V,this.first,this.last,this.numItemsInViewport,this.d_numToleratedItems,x);I=h(V,G,this.first,this.last,this.numItemsInViewport,this.d_numToleratedItems,x),$=y(V,I,this.last,this.numItemsInViewport,this.d_numToleratedItems),P=I!==this.first||$!==this.last||this.isRangeChanged,A=L}}return{first:I,last:$,isRangeChanged:P,scrollPos:A}},onScrollChange:function(e){var n=this.onScrollPositionChange(e),i=n.first,s=n.last,o=n.isRangeChanged,c=n.scrollPos;if(o){var p={first:i,last:s};if(this.setContentPosition(p),this.first=i,this.last=s,this.lastScrollPos=c,this.$emit("scroll-index-change",p),this.lazy&&this.isPageChanged(i)){var m,g,h={first:this.step?Math.min(this.getPageByFirst(i)*this.step,(((m=this.items)===null||m===void 0?void 0:m.length)||0)-this.step):i,last:Math.min(this.step?(this.getPageByFirst(i)+1)*this.step:s,((g=this.items)===null||g===void 0?void 0:g.length)||0)},y=this.lazyLoadState.first!==h.first||this.lazyLoadState.last!==h.last;y&&this.$emit("lazy-load",h),this.lazyLoadState=h}}},onScroll:function(e){var n=this;if(this.$emit("scroll",e),this.delay){if(this.scrollTimeout&&clearTimeout(this.scrollTimeout),this.isPageChanged()){if(!this.d_loading&&this.showLoader){var i=this.onScrollPositionChange(e),s=i.isRangeChanged,o=s||(this.step?this.isPageChanged():!1);o&&(this.d_loading=!0)}this.scrollTimeout=setTimeout(function(){n.onScrollChange(e),n.d_loading&&n.showLoader&&(!n.lazy||n.loading===void 0)&&(n.d_loading=!1,n.page=n.getPageByFirst())},this.delay)}}else this.onScrollChange(e)},onResize:function(){var e=this;this.resizeTimeout&&clearTimeout(this.resizeTimeout),this.resizeTimeout=setTimeout(function(){if(Vt(e.element)){var n=e.isBoth(),i=e.isVertical(),s=e.isHorizontal(),o=[Le(e.element),_e(e.element)],c=o[0],p=o[1],m=c!==e.defaultWidth,g=p!==e.defaultHeight,h=n?m||g:s?m:i?g:!1;h&&(e.d_numToleratedItems=e.numToleratedItems,e.defaultWidth=c,e.defaultHeight=p,e.defaultContentWidth=Le(e.content),e.defaultContentHeight=_e(e.content),e.init())}},this.resizeDelay)},bindResizeListener:function(){var e=this;this.resizeListener||(this.resizeListener=this.onResize.bind(this),window.addEventListener("resize",this.resizeListener),window.addEventListener("orientationchange",this.resizeListener),this.resizeObserver=new ResizeObserver(function(){e.onResize()}),this.resizeObserver.observe(this.element))},unbindResizeListener:function(){this.resizeListener&&(window.removeEventListener("resize",this.resizeListener),window.removeEventListener("orientationchange",this.resizeListener),this.resizeListener=null),this.resizeObserver&&(this.resizeObserver.disconnect(),this.resizeObserver=null)},getOptions:function(e){var n=(this.items||[]).length,i=this.isBoth()?this.first.rows+e:this.first+e;return{index:i,count:n,first:i===0,last:i===n-1,even:i%2===0,odd:i%2!==0}},getLoaderOptions:function(e,n){var i=this.loaderArr.length;return Me({index:e,count:i,first:e===0,last:e===i-1,even:e%2===0,odd:e%2!==0},n)},getPageByFirst:function(e){return Math.floor(((e??this.first)+this.d_numToleratedItems*4)/(this.step||1))},isPageChanged:function(e){return this.step&&!this.lazy?this.page!==this.getPageByFirst(e??this.first):!0},setContentEl:function(e){this.content=e||this.content||an(this.element,'[data-pc-section="content"]')},elementRef:function(e){this.element=e},contentRef:function(e){this.content=e}},computed:{containerClass:function(){return["p-virtualscroller",this.class,{"p-virtualscroller-inline":this.inline,"p-virtualscroller-both p-both-scroll":this.isBoth(),"p-virtualscroller-horizontal p-horizontal-scroll":this.isHorizontal()}]},contentClass:function(){return["p-virtualscroller-content",{"p-virtualscroller-loading":this.d_loading}]},loaderClass:function(){return["p-virtualscroller-loader",{"p-virtualscroller-loader-mask":!this.$slots.loader}]},loadedItems:function(){var e=this;return this.items&&!this.d_loading?this.isBoth()?this.items.slice(this.appendOnly?0:this.first.rows,this.last.rows).map(function(n){return e.columns?n:n.slice(e.appendOnly?0:e.first.cols,e.last.cols)}):this.isHorizontal()&&this.columns?this.items:this.items.slice(this.appendOnly?0:this.first,this.last):[]},loadedRows:function(){return this.d_loading?this.loaderDisabled?this.loaderArr:[]:this.loadedItems},loadedColumns:function(){if(this.columns){var e=this.isBoth(),n=this.isHorizontal();if(e||n)return this.d_loading&&this.loaderDisabled?e?this.loaderArr[0]:this.loaderArr:this.columns.slice(e?this.first.cols:this.first,e?this.last.cols:this.last)}return this.columns}},components:{SpinnerIcon:sn}},jo=["tabindex"];function Ko(t,e,n,i,s,o){var c=re("SpinnerIcon");return t.disabled?(r(),d(J,{key:1},[_(t.$slots,"default"),_(t.$slots,"content",{items:t.items,rows:t.items,columns:o.loadedColumns})],64)):(r(),d("div",w({key:0,ref:o.elementRef,class:o.containerClass,tabindex:t.tabindex,style:t.style,onScroll:e[0]||(e[0]=function(){return o.onScroll&&o.onScroll.apply(o,arguments)})},t.ptmi("root")),[_(t.$slots,"content",{styleClass:o.contentClass,items:o.loadedItems,getItemOptions:o.getOptions,loading:s.d_loading,getLoaderOptions:o.getLoaderOptions,itemSize:t.itemSize,rows:o.loadedRows,columns:o.loadedColumns,contentRef:o.contentRef,spacerStyle:s.spacerStyle,contentStyle:s.contentStyle,vertical:o.isVertical(),horizontal:o.isHorizontal(),both:o.isBoth()},function(){return[f("div",w({ref:o.contentRef,class:o.contentClass,style:s.contentStyle},t.ptm("content")),[(r(!0),d(J,null,ae(o.loadedItems,function(p,m){return _(t.$slots,"item",{key:m,item:p,options:o.getOptions(m)})}),128))],16)]}),t.showSpacer?(r(),d("div",w({key:0,class:"p-virtualscroller-spacer",style:s.spacerStyle},t.ptm("spacer")),null,16)):b("",!0),!t.loaderDisabled&&t.showLoader&&s.d_loading?(r(),d("div",w({key:1,class:o.loaderClass},t.ptm("loader")),[t.$slots&&t.$slots.loader?(r(!0),d(J,{key:0},ae(s.loaderArr,function(p,m){return _(t.$slots,"loader",{key:m,options:o.getLoaderOptions(m,o.isBoth()&&{numCols:t.d_numItemsInViewport.cols})})}),128)):b("",!0),_(t.$slots,"loadingicon",{},function(){return[F(c,w({spin:"",class:"p-virtualscroller-loading-icon"},t.ptm("loadingIcon")),null,16)]})],16)):b("",!0)],16,jo))}yn.render=Ko;var Ho=`
    .p-autocomplete {
        display: inline-flex;
    }

    .p-autocomplete-loader {
        position: absolute;
        top: 50%;
        margin-top: -0.5rem;
        inset-inline-end: dt('autocomplete.padding.x');
    }

    .p-autocomplete:has(.p-autocomplete-dropdown) .p-autocomplete-loader {
        inset-inline-end: calc(dt('autocomplete.dropdown.width') + dt('autocomplete.padding.x'));
    }

    .p-autocomplete:has(.p-autocomplete-dropdown) .p-autocomplete-input {
        flex: 1 1 auto;
        width: 1%;
    }

    .p-autocomplete:has(.p-autocomplete-dropdown) .p-autocomplete-input,
    .p-autocomplete:has(.p-autocomplete-dropdown) .p-autocomplete-input-multiple {
        border-start-end-radius: 0;
        border-end-end-radius: 0;
    }

    .p-autocomplete-dropdown {
        cursor: pointer;
        display: inline-flex;
        user-select: none;
        align-items: center;
        justify-content: center;
        overflow: hidden;
        position: relative;
        width: dt('autocomplete.dropdown.width');
        border-start-end-radius: dt('autocomplete.dropdown.border.radius');
        border-end-end-radius: dt('autocomplete.dropdown.border.radius');
        background: dt('autocomplete.dropdown.background');
        border: 1px solid dt('autocomplete.dropdown.border.color');
        border-inline-start: 0 none;
        color: dt('autocomplete.dropdown.color');
        transition:
            background dt('autocomplete.transition.duration'),
            color dt('autocomplete.transition.duration'),
            border-color dt('autocomplete.transition.duration'),
            outline-color dt('autocomplete.transition.duration'),
            box-shadow dt('autocomplete.transition.duration');
        outline-color: transparent;
    }

    .p-autocomplete-dropdown:not(:disabled):hover {
        background: dt('autocomplete.dropdown.hover.background');
        border-color: dt('autocomplete.dropdown.hover.border.color');
        color: dt('autocomplete.dropdown.hover.color');
    }

    .p-autocomplete-dropdown:not(:disabled):active {
        background: dt('autocomplete.dropdown.active.background');
        border-color: dt('autocomplete.dropdown.active.border.color');
        color: dt('autocomplete.dropdown.active.color');
    }

    .p-autocomplete-dropdown:focus-visible {
        box-shadow: dt('autocomplete.dropdown.focus.ring.shadow');
        outline: dt('autocomplete.dropdown.focus.ring.width') dt('autocomplete.dropdown.focus.ring.style') dt('autocomplete.dropdown.focus.ring.color');
        outline-offset: dt('autocomplete.dropdown.focus.ring.offset');
    }

    .p-autocomplete-overlay {
        position: absolute;
        top: 0;
        left: 0;
        background: dt('autocomplete.overlay.background');
        color: dt('autocomplete.overlay.color');
        border: 1px solid dt('autocomplete.overlay.border.color');
        border-radius: dt('autocomplete.overlay.border.radius');
        box-shadow: dt('autocomplete.overlay.shadow');
        min-width: 100%;
    }

    .p-autocomplete-list-container {
        overflow: auto;
    }

    .p-autocomplete-list {
        margin: 0;
        list-style-type: none;
        display: flex;
        flex-direction: column;
        gap: dt('autocomplete.list.gap');
        padding: dt('autocomplete.list.padding');
    }

    .p-autocomplete-option {
        cursor: pointer;
        white-space: nowrap;
        position: relative;
        overflow: hidden;
        display: flex;
        align-items: center;
        padding: dt('autocomplete.option.padding');
        border: 0 none;
        color: dt('autocomplete.option.color');
        background: transparent;
        transition:
            background dt('autocomplete.transition.duration'),
            color dt('autocomplete.transition.duration'),
            border-color dt('autocomplete.transition.duration');
        border-radius: dt('autocomplete.option.border.radius');
    }

    .p-autocomplete-option:not(.p-autocomplete-option-selected):not(.p-disabled).p-focus {
        background: dt('autocomplete.option.focus.background');
        color: dt('autocomplete.option.focus.color');
    }

    .p-autocomplete-option:not(.p-autocomplete-option-selected):not(.p-disabled):hover {
        background: dt('autocomplete.option.focus.background');
        color: dt('autocomplete.option.focus.color');
    }

    .p-autocomplete-option-selected {
        background: dt('autocomplete.option.selected.background');
        color: dt('autocomplete.option.selected.color');
    }

    .p-autocomplete-option-selected.p-focus {
        background: dt('autocomplete.option.selected.focus.background');
        color: dt('autocomplete.option.selected.focus.color');
    }

    .p-autocomplete-option-group {
        margin: 0;
        padding: dt('autocomplete.option.group.padding');
        color: dt('autocomplete.option.group.color');
        background: dt('autocomplete.option.group.background');
        font-weight: dt('autocomplete.option.group.font.weight');
    }

    .p-autocomplete-input-multiple {
        margin: 0;
        list-style-type: none;
        cursor: text;
        overflow: hidden;
        display: flex;
        align-items: center;
        flex-wrap: wrap;
        padding: calc(dt('autocomplete.padding.y') / 2) dt('autocomplete.padding.x');
        gap: calc(dt('autocomplete.padding.y') / 2);
        color: dt('autocomplete.color');
        background: dt('autocomplete.background');
        border: 1px solid dt('autocomplete.border.color');
        border-radius: dt('autocomplete.border.radius');
        width: 100%;
        transition:
            background dt('autocomplete.transition.duration'),
            color dt('autocomplete.transition.duration'),
            border-color dt('autocomplete.transition.duration'),
            outline-color dt('autocomplete.transition.duration'),
            box-shadow dt('autocomplete.transition.duration');
        outline-color: transparent;
        box-shadow: dt('autocomplete.shadow');
    }

    .p-autocomplete-input-multiple.p-disabled {
        opacity: 1;
        background: dt('autocomplete.disabled.background');
        color: dt('autocomplete.disabled.color');
    }

    .p-autocomplete-input-multiple:not(.p-disabled):hover {
        border-color: dt('autocomplete.hover.border.color');
    }

    .p-autocomplete.p-focus .p-autocomplete-input-multiple:not(.p-disabled) {
        border-color: dt('autocomplete.focus.border.color');
        box-shadow: dt('autocomplete.focus.ring.shadow');
        outline: dt('autocomplete.focus.ring.width') dt('autocomplete.focus.ring.style') dt('autocomplete.focus.ring.color');
        outline-offset: dt('autocomplete.focus.ring.offset');
    }

    .p-autocomplete.p-invalid .p-autocomplete-input-multiple {
        border-color: dt('autocomplete.invalid.border.color');
    }

    .p-variant-filled.p-autocomplete-input-multiple {
        background: dt('autocomplete.filled.background');
    }

    .p-autocomplete-input-multiple.p-variant-filled:not(.p-disabled):hover {
        background: dt('autocomplete.filled.hover.background');
    }

    .p-autocomplete.p-focus .p-autocomplete-input-multiple.p-variant-filled:not(.p-disabled) {
        background: dt('autocomplete.filled.focus.background');
    }

    .p-autocomplete-chip.p-chip {
        padding-block-start: calc(dt('autocomplete.padding.y') / 2);
        padding-block-end: calc(dt('autocomplete.padding.y') / 2);
        border-radius: dt('autocomplete.chip.border.radius');
    }

    .p-autocomplete-input-multiple:has(.p-autocomplete-chip) {
        padding-inline-start: calc(dt('autocomplete.padding.y') / 2);
        padding-inline-end: calc(dt('autocomplete.padding.y') / 2);
    }

    .p-autocomplete-chip-item.p-focus .p-autocomplete-chip {
        background: dt('autocomplete.chip.focus.background');
        color: dt('autocomplete.chip.focus.color');
    }

    .p-autocomplete-input-chip {
        flex: 1 1 auto;
        display: inline-flex;
        padding-block-start: calc(dt('autocomplete.padding.y') / 2);
        padding-block-end: calc(dt('autocomplete.padding.y') / 2);
    }

    .p-autocomplete-input-chip input {
        border: 0 none;
        outline: 0 none;
        background: transparent;
        margin: 0;
        padding: 0;
        box-shadow: none;
        border-radius: 0;
        width: 100%;
        font-family: inherit;
        font-feature-settings: inherit;
        font-size: 1rem;
        color: inherit;
    }

    .p-autocomplete-input-chip input::placeholder {
        color: dt('autocomplete.placeholder.color');
    }

    .p-autocomplete.p-invalid .p-autocomplete-input-chip input::placeholder {
        color: dt('autocomplete.invalid.placeholder.color');
    }

    .p-autocomplete-empty-message {
        padding: dt('autocomplete.empty.message.padding');
    }

    .p-autocomplete-fluid {
        display: flex;
    }

    .p-autocomplete-fluid:has(.p-autocomplete-dropdown) .p-autocomplete-input {
        width: 1%;
    }

    .p-autocomplete:has(.p-inputtext-sm) .p-autocomplete-dropdown {
        width: dt('autocomplete.dropdown.sm.width');
    }

    .p-autocomplete:has(.p-inputtext-sm) .p-autocomplete-dropdown .p-icon {
        font-size: dt('form.field.sm.font.size');
        width: dt('form.field.sm.font.size');
        height: dt('form.field.sm.font.size');
    }

    .p-autocomplete:has(.p-inputtext-lg) .p-autocomplete-dropdown {
        width: dt('autocomplete.dropdown.lg.width');
    }

    .p-autocomplete:has(.p-inputtext-lg) .p-autocomplete-dropdown .p-icon {
        font-size: dt('form.field.lg.font.size');
        width: dt('form.field.lg.font.size');
        height: dt('form.field.lg.font.size');
    }

    .p-autocomplete-clear-icon {
        position: absolute;
        top: 50%;
        margin-top: -0.5rem;
        cursor: pointer;
        color: dt('form.field.icon.color');
        inset-inline-end: dt('autocomplete.padding.x');
    }

    .p-autocomplete:has(.p-autocomplete-dropdown) .p-autocomplete-clear-icon {
        inset-inline-end: calc(dt('autocomplete.padding.x') + dt('autocomplete.dropdown.width'));
    }

    .p-autocomplete:has(.p-autocomplete-clear-icon) .p-autocomplete-input {
        padding-inline-end: calc((dt('form.field.padding.x') * 2) + dt('icon.size'));
    }

    .p-inputgroup .p-autocomplete-dropdown {
        border-radius: 0;
    }

    .p-inputgroup > .p-autocomplete:last-child:has(.p-autocomplete-dropdown) > .p-autocomplete-input {
        border-start-end-radius: 0;
        border-end-end-radius: 0;
    }

    .p-inputgroup > .p-autocomplete:last-child .p-autocomplete-dropdown {
        border-start-end-radius: dt('autocomplete.dropdown.border.radius');
        border-end-end-radius: dt('autocomplete.dropdown.border.radius');
    }
`,No={root:{position:"relative"}},Uo={root:function(e){var n=e.instance;return["p-autocomplete p-component p-inputwrapper",{"p-invalid":n.$invalid,"p-focus":n.focused,"p-inputwrapper-filled":n.$filled||ge(n.inputValue),"p-inputwrapper-focus":n.focused,"p-autocomplete-open":n.overlayVisible,"p-autocomplete-fluid":n.$fluid,"p-autocomplete-clearable":n.isClearIconVisible}]},pcInputText:"p-autocomplete-input",inputMultiple:function(e){var n=e.instance,i=e.props;return["p-autocomplete-input-multiple",{"p-variant-filled":n.$variant==="filled","p-disabled":i.disabled}]},clearIcon:"p-autocomplete-clear-icon",chipItem:function(e){var n=e.instance,i=e.i;return["p-autocomplete-chip-item",{"p-focus":n.focusedMultipleOptionIndex===i}]},pcChip:"p-autocomplete-chip",chipIcon:"p-autocomplete-chip-icon",inputChip:"p-autocomplete-input-chip",loader:"p-autocomplete-loader",dropdown:"p-autocomplete-dropdown",overlay:"p-autocomplete-overlay p-component",listContainer:"p-autocomplete-list-container",list:"p-autocomplete-list",optionGroup:"p-autocomplete-option-group",option:function(e){var n=e.instance,i=e.option,s=e.i,o=e.getItemOptions;return["p-autocomplete-option",{"p-autocomplete-option-selected":n.isSelected(i),"p-focus":n.focusedOptionIndex===n.getOptionIndex(s,o),"p-disabled":n.isOptionDisabled(i)}]},emptyMessage:"p-autocomplete-empty-message"},Wo=ye.extend({name:"autocomplete",style:Ho,classes:Uo,inlineStyles:No}),Go={name:"BaseAutoComplete",extends:gn,props:{suggestions:{type:Array,default:null},optionLabel:null,optionDisabled:null,optionGroupLabel:null,optionGroupChildren:null,scrollHeight:{type:String,default:"14rem"},dropdown:{type:Boolean,default:!1},dropdownMode:{type:String,default:"blank"},multiple:{type:Boolean,default:!1},loading:{type:Boolean,default:!1},placeholder:{type:String,default:null},dataKey:{type:String,default:null},minLength:{type:Number,default:1},delay:{type:Number,default:300},appendTo:{type:[String,Object],default:"body"},forceSelection:{type:Boolean,default:!1},completeOnFocus:{type:Boolean,default:!1},showClear:{type:Boolean,default:!1},inputId:{type:String,default:null},inputStyle:{type:Object,default:null},inputClass:{type:[String,Object],default:null},panelStyle:{type:Object,default:null},panelClass:{type:[String,Object],default:null},overlayStyle:{type:Object,default:null},overlayClass:{type:[String,Object],default:null},dropdownIcon:{type:String,default:null},dropdownClass:{type:[String,Object],default:null},loader:{type:String,default:null},loadingIcon:{type:String,default:null},removeTokenIcon:{type:String,default:null},chipIcon:{type:String,default:null},virtualScrollerOptions:{type:Object,default:null},autoOptionFocus:{type:Boolean,default:!1},selectOnFocus:{type:Boolean,default:!1},focusOnHover:{type:Boolean,default:!0},searchLocale:{type:String,default:void 0},searchMessage:{type:String,default:null},selectionMessage:{type:String,default:null},emptySelectionMessage:{type:String,default:null},emptySearchMessage:{type:String,default:null},showEmptyMessage:{type:Boolean,default:!0},tabindex:{type:Number,default:0},typeahead:{type:Boolean,default:!0},ariaLabel:{type:String,default:null},ariaLabelledby:{type:String,default:null}},style:Wo,provide:function(){return{$pcAutoComplete:this,$parentInstance:this}}};function Ut(t,e,n){return(e=Zo(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Zo(t){var e=Yo(t,"string");return Oe(e)=="symbol"?e:e+""}function Yo(t,e){if(Oe(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Oe(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}function Oe(t){"@babel/helpers - typeof";return Oe=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Oe(t)}function Qe(t){return qo(t)||Qo(t)||Jo(t)||Xo()}function Xo(){throw new TypeError(`Invalid attempt to spread non-iterable instance.
In order to be iterable, non-array objects must have a [Symbol.iterator]() method.`)}function Jo(t,e){if(t){if(typeof t=="string")return ft(t,e);var n={}.toString.call(t).slice(8,-1);return n==="Object"&&t.constructor&&(n=t.constructor.name),n==="Map"||n==="Set"?Array.from(t):n==="Arguments"||/^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(n)?ft(t,e):void 0}}function Qo(t){if(typeof Symbol<"u"&&t[Symbol.iterator]!=null||t["@@iterator"]!=null)return Array.from(t)}function qo(t){if(Array.isArray(t))return ft(t)}function ft(t,e){(e==null||e>t.length)&&(e=t.length);for(var n=0,i=Array(e);n<e;n++)i[n]=t[n];return i}var bn={name:"AutoComplete",extends:Go,inheritAttrs:!1,emits:["change","focus","blur","item-select","item-unselect","option-select","option-unselect","dropdown-click","clear","complete","before-show","before-hide","show","hide"],inject:{$pcFluid:{default:null}},outsideClickListener:null,resizeListener:null,scrollHandler:null,overlay:null,virtualScroller:null,searchTimeout:null,dirty:!1,startRangeIndex:-1,data:function(){return{clicked:!1,focused:!1,focusedOptionIndex:-1,focusedMultipleOptionIndex:-1,overlayVisible:!1,searching:!1}},watch:{suggestions:function(){this.searching&&(this.show(),this.focusedOptionIndex=this.overlayVisible&&this.autoOptionFocus?this.findFirstFocusedOptionIndex():-1,this.searching=!1,!this.showEmptyMessage&&this.visibleOptions.length===0&&this.hide()),this.autoUpdateModel()}},mounted:function(){this.autoUpdateModel()},updated:function(){this.overlayVisible&&this.alignOverlay()},beforeUnmount:function(){this.unbindOutsideClickListener(),this.unbindResizeListener(),this.scrollHandler&&(this.scrollHandler.destroy(),this.scrollHandler=null),this.overlay&&(Se.clear(this.overlay),this.overlay=null)},methods:{getOptionIndex:function(e,n){return this.virtualScrollerDisabled?e:n&&n(e).index},getOptionLabel:function(e){return this.optionLabel?Pe(e,this.optionLabel):e},getOptionValue:function(e){return e},getOptionRenderKey:function(e,n){return(this.dataKey?Pe(e,this.dataKey):this.getOptionLabel(e))+"_"+n},getPTOptions:function(e,n,i,s){return this.ptm(s,{context:{option:e,index:i,selected:this.isSelected(e),focused:this.focusedOptionIndex===this.getOptionIndex(i,n),disabled:this.isOptionDisabled(e)}})},isOptionDisabled:function(e){return this.optionDisabled?Pe(e,this.optionDisabled):!1},isOptionGroup:function(e){return this.optionGroupLabel&&e.optionGroup&&e.group},getOptionGroupLabel:function(e){return Pe(e,this.optionGroupLabel)},getOptionGroupChildren:function(e){return Pe(e,this.optionGroupChildren)},getAriaPosInset:function(e){var n=this;return(this.optionGroupLabel?e-this.visibleOptions.slice(0,e).filter(function(i){return n.isOptionGroup(i)}).length:e)+1},show:function(e){this.$emit("before-show"),this.dirty=!0,this.overlayVisible=!0,this.focusedOptionIndex=this.focusedOptionIndex!==-1?this.focusedOptionIndex:this.autoOptionFocus?this.findFirstFocusedOptionIndex():-1,e&&ie(this.multiple?this.$refs.focusInput:this.$refs.focusInput.$el)},hide:function(e){var n=this,i=function(){var o;n.$emit("before-hide"),n.dirty=e,n.overlayVisible=!1,n.clicked=!1,n.focusedOptionIndex=-1,e&&ie(n.multiple?n.$refs.focusInput:(o=n.$refs.focusInput)===null||o===void 0?void 0:o.$el)};setTimeout(function(){i()},0)},onFocus:function(e){this.disabled||(!this.dirty&&this.completeOnFocus&&this.search(e,e.target.value,"focus"),this.dirty=!0,this.focused=!0,this.overlayVisible&&(this.focusedOptionIndex=this.focusedOptionIndex!==-1?this.focusedOptionIndex:this.overlayVisible&&this.autoOptionFocus?this.findFirstFocusedOptionIndex():-1,this.scrollInView(this.focusedOptionIndex)),this.$emit("focus",e))},onBlur:function(e){var n,i;this.dirty=!1,this.focused=!1,this.focusedOptionIndex=-1,this.$emit("blur",e),(n=(i=this.formField).onBlur)===null||n===void 0||n.call(i)},onKeyDown:function(e){if(this.disabled){e.preventDefault();return}switch(e.code){case"ArrowDown":this.onArrowDownKey(e);break;case"ArrowUp":this.onArrowUpKey(e);break;case"ArrowLeft":this.onArrowLeftKey(e);break;case"ArrowRight":this.onArrowRightKey(e);break;case"Home":this.onHomeKey(e);break;case"End":this.onEndKey(e);break;case"PageDown":this.onPageDownKey(e);break;case"PageUp":this.onPageUpKey(e);break;case"Enter":case"NumpadEnter":this.onEnterKey(e);break;case"Space":this.onSpaceKey(e);break;case"Escape":this.onEscapeKey(e);break;case"Tab":this.onTabKey(e);break;case"ShiftLeft":case"ShiftRight":this.onShiftKey(e);break;case"Backspace":this.onBackspaceKey(e);break}this.clicked=!1},onInput:function(e){var n=this;if(this.typeahead){this.searchTimeout&&clearTimeout(this.searchTimeout);var i=e.target.value;this.multiple||this.updateModel(e,i),i.length===0?(this.searching=!1,this.hide(),this.$emit("clear")):i.length>=this.minLength?(this.focusedOptionIndex=-1,this.searchTimeout=setTimeout(function(){n.search(e,i,"input")},this.delay)):(this.searching=!1,this.hide())}},onChange:function(e){var n=this;if(this.forceSelection){var i=!1;if(this.visibleOptions&&!this.multiple){var s,o=this.multiple?this.$refs.focusInput.value:(s=this.$refs.focusInput)===null||s===void 0||(s=s.$el)===null||s===void 0?void 0:s.value,c=this.visibleOptions.find(function(g){return n.isOptionMatched(g,o||"")});c!==void 0&&(i=!0,!this.isSelected(c)&&this.onOptionSelect(e,c))}if(!i){if(this.multiple)this.$refs.focusInput.value="";else{var p,m=(p=this.$refs.focusInput)===null||p===void 0?void 0:p.$el;m&&(m.value="")}this.$emit("clear"),!this.multiple&&this.updateModel(e,null)}}},onMultipleContainerFocus:function(){this.disabled||(this.focused=!0)},onMultipleContainerBlur:function(){this.focusedMultipleOptionIndex=-1,this.focused=!1},onMultipleContainerKeyDown:function(e){if(this.disabled){e.preventDefault();return}switch(e.code){case"ArrowLeft":this.onArrowLeftKeyOnMultiple(e);break;case"ArrowRight":this.onArrowRightKeyOnMultiple(e);break;case"Backspace":this.onBackspaceKeyOnMultiple(e);break}},onContainerClick:function(e){this.clicked=!0,!(this.disabled||this.searching||this.loading||this.isDropdownClicked(e))&&(!this.overlay||!this.overlay.contains(e.target))&&ie(this.multiple?this.$refs.focusInput:this.$refs.focusInput.$el)},onDropdownClick:function(e){var n=void 0;if(this.overlayVisible)this.hide(!0);else{var i=this.multiple?this.$refs.focusInput:this.$refs.focusInput.$el;ie(i),n=i.value,this.dropdownMode==="blank"?this.search(e,"","dropdown"):this.dropdownMode==="current"&&this.search(e,n,"dropdown")}this.$emit("dropdown-click",{originalEvent:e,query:n})},onOptionSelect:function(e,n){var i=arguments.length>2&&arguments[2]!==void 0?arguments[2]:!0,s=this.getOptionValue(n);this.multiple?(this.$refs.focusInput.value="",this.isSelected(n)||this.updateModel(e,[].concat(Qe(this.d_value||[]),[s]))):this.updateModel(e,s),this.$emit("item-select",{originalEvent:e,value:n}),this.$emit("option-select",{originalEvent:e,value:n}),i&&this.hide(!0)},onOptionMouseMove:function(e,n){this.focusOnHover&&this.changeFocusedOptionIndex(e,n)},onOptionSelectRange:function(e){var n=this,i=arguments.length>1&&arguments[1]!==void 0?arguments[1]:-1,s=arguments.length>2&&arguments[2]!==void 0?arguments[2]:-1;if(i===-1&&(i=this.findNearestSelectedOptionIndex(s,!0)),s===-1&&(s=this.findNearestSelectedOptionIndex(i)),i!==-1&&s!==-1){var o=Math.min(i,s),c=Math.max(i,s),p=this.visibleOptions.slice(o,c+1).filter(function(m){return n.isValidOption(m)}).filter(function(m){return!n.isSelected(m)}).map(function(m){return n.getOptionValue(m)});this.updateModel(e,[].concat(Qe(this.d_value||[]),Qe(p)))}},onClearClick:function(e){this.updateModel(e,null),this.$emit("clear")},onOverlayClick:function(e){Do.emit("overlay-click",{originalEvent:e,target:this.$el})},onOverlayKeyDown:function(e){switch(e.code){case"Escape":this.onEscapeKey(e);break}},onArrowDownKey:function(e){if(this.overlayVisible){var n=this.focusedOptionIndex!==-1?this.findNextOptionIndex(this.focusedOptionIndex):this.clicked?this.findFirstOptionIndex():this.findFirstFocusedOptionIndex();this.multiple&&e.shiftKey&&this.onOptionSelectRange(e,this.startRangeIndex,n),this.changeFocusedOptionIndex(e,n),e.preventDefault()}},onArrowUpKey:function(e){if(this.overlayVisible)if(e.altKey)this.focusedOptionIndex!==-1&&this.onOptionSelect(e,this.visibleOptions[this.focusedOptionIndex]),this.overlayVisible&&this.hide(),e.preventDefault();else{var n=this.focusedOptionIndex!==-1?this.findPrevOptionIndex(this.focusedOptionIndex):this.clicked?this.findLastOptionIndex():this.findLastFocusedOptionIndex();this.multiple&&e.shiftKey&&this.onOptionSelectRange(e,n,this.startRangeIndex),this.changeFocusedOptionIndex(e,n),e.preventDefault()}},onArrowLeftKey:function(e){var n=e.currentTarget;this.focusedOptionIndex=-1,this.multiple&&(oi(n.value)&&this.$filled?(ie(this.$refs.multiContainer),this.focusedMultipleOptionIndex=this.d_value.length):e.stopPropagation())},onArrowRightKey:function(e){this.focusedOptionIndex=-1,this.multiple&&e.stopPropagation()},onHomeKey:function(e){var n=e.currentTarget,i=n.value.length,s=e.metaKey||e.ctrlKey,o=this.findFirstOptionIndex();this.multiple&&e.shiftKey&&s&&this.onOptionSelectRange(e,o,this.startRangeIndex),n.setSelectionRange(0,e.shiftKey?i:0),this.focusedOptionIndex=-1,e.preventDefault()},onEndKey:function(e){var n=e.currentTarget,i=n.value.length,s=e.metaKey||e.ctrlKey,o=this.findLastOptionIndex();this.multiple&&e.shiftKey&&s&&this.onOptionSelectRange(e,this.startRangeIndex,o),n.setSelectionRange(e.shiftKey?0:i,i),this.focusedOptionIndex=-1,e.preventDefault()},onPageUpKey:function(e){this.scrollInView(0),e.preventDefault()},onPageDownKey:function(e){this.scrollInView(this.visibleOptions.length-1),e.preventDefault()},onEnterKey:function(e){this.typeahead?this.overlayVisible?(this.focusedOptionIndex!==-1&&(this.multiple&&e.shiftKey?this.onOptionSelectRange(e,this.focusedOptionIndex):this.onOptionSelect(e,this.visibleOptions[this.focusedOptionIndex]),e.preventDefault()),this.hide()):(this.focusedOptionIndex=-1,this.onArrowDownKey(e)):this.multiple&&(e.target.value.trim()&&(this.updateModel(e,[].concat(Qe(this.d_value||[]),[e.target.value.trim()])),this.$refs.focusInput.value=""),e.preventDefault())},onSpaceKey:function(e){!this.autoOptionFocus&&this.focusedOptionIndex!==-1&&this.onEnterKey(e)},onEscapeKey:function(e){this.overlayVisible&&this.hide(!0),e.preventDefault()},onTabKey:function(e){this.focusedOptionIndex!==-1&&this.onOptionSelect(e,this.visibleOptions[this.focusedOptionIndex]),this.overlayVisible&&this.hide()},onShiftKey:function(){this.startRangeIndex=this.focusedOptionIndex},onBackspaceKey:function(e){if(this.multiple){if(ge(this.d_value)&&!this.$refs.focusInput.value){var n=this.d_value[this.d_value.length-1],i=this.d_value.slice(0,-1);this.writeValue(i,e),this.$emit("item-unselect",{originalEvent:e,value:n}),this.$emit("option-unselect",{originalEvent:e,value:n})}e.stopPropagation()}},onArrowLeftKeyOnMultiple:function(){this.focusedMultipleOptionIndex=this.focusedMultipleOptionIndex<1?0:this.focusedMultipleOptionIndex-1},onArrowRightKeyOnMultiple:function(){this.focusedMultipleOptionIndex++,this.focusedMultipleOptionIndex>this.d_value.length-1&&(this.focusedMultipleOptionIndex=-1,ie(this.$refs.focusInput))},onBackspaceKeyOnMultiple:function(e){this.focusedMultipleOptionIndex!==-1&&this.removeOption(e,this.focusedMultipleOptionIndex)},onOverlayEnter:function(e){Se.set("overlay",e,this.$primevue.config.zIndex.overlay),on(e,{position:"absolute",top:"0"}),this.alignOverlay(),this.$attrSelector&&e.setAttribute(this.$attrSelector,"")},onOverlayAfterEnter:function(){this.bindOutsideClickListener(),this.bindScrollListener(),this.bindResizeListener(),this.$emit("show")},onOverlayLeave:function(e){e.style.pointerEvents="none",this.unbindOutsideClickListener(),this.unbindScrollListener(),this.unbindResizeListener(),this.$emit("hide"),this.overlay=null},onOverlayAfterLeave:function(e){Se.clear(e)},alignOverlay:function(){var e=this.multiple?this.$refs.multiContainer:this.$refs.focusInput.$el;this.appendTo==="self"?ni(this.overlay,e):(this.overlay.style.minWidth=nn(e)+"px",ii(this.overlay,e))},bindOutsideClickListener:function(){var e=this;this.outsideClickListener||(this.outsideClickListener=function(n){e.overlayVisible&&e.overlay&&e.isOutsideClicked(n)&&e.hide()},document.addEventListener("click",this.outsideClickListener,!0))},unbindOutsideClickListener:function(){this.outsideClickListener&&(document.removeEventListener("click",this.outsideClickListener,!0),this.outsideClickListener=null)},bindScrollListener:function(){var e=this;this.scrollHandler||(this.scrollHandler=new oo(this.$refs.container,function(){e.overlayVisible&&e.hide()})),this.scrollHandler.bindScrollListener()},unbindScrollListener:function(){this.scrollHandler&&this.scrollHandler.unbindScrollListener()},bindResizeListener:function(){var e=this;this.resizeListener||(this.resizeListener=function(){e.overlayVisible&&!ti()&&e.hide()},window.addEventListener("resize",this.resizeListener))},unbindResizeListener:function(){this.resizeListener&&(window.removeEventListener("resize",this.resizeListener),this.resizeListener=null)},isOutsideClicked:function(e){return!this.overlay.contains(e.target)&&!this.isInputClicked(e)&&!this.isDropdownClicked(e)},isInputClicked:function(e){return this.multiple?e.target===this.$refs.multiContainer||this.$refs.multiContainer.contains(e.target):e.target===this.$refs.focusInput.$el},isDropdownClicked:function(e){return this.$refs.dropdownButton?e.target===this.$refs.dropdownButton||this.$refs.dropdownButton.contains(e.target):!1},isOptionMatched:function(e,n){var i;return this.isValidOption(e)&&((i=this.getOptionLabel(e))===null||i===void 0?void 0:i.toLocaleLowerCase(this.searchLocale))===n.toLocaleLowerCase(this.searchLocale)},isValidOption:function(e){return ge(e)&&!(this.isOptionDisabled(e)||this.isOptionGroup(e))},isValidSelectedOption:function(e){return this.isValidOption(e)&&this.isSelected(e)},isEquals:function(e,n){return ei(e,n,this.equalityKey)},isSelected:function(e){var n=this,i=this.getOptionValue(e);return this.multiple?(this.d_value||[]).some(function(s){return n.isEquals(s,i)}):this.isEquals(this.d_value,this.getOptionValue(e))},findFirstOptionIndex:function(){var e=this;return this.visibleOptions.findIndex(function(n){return e.isValidOption(n)})},findLastOptionIndex:function(){var e=this;return rt(this.visibleOptions,function(n){return e.isValidOption(n)})},findNextOptionIndex:function(e){var n=this,i=e<this.visibleOptions.length-1?this.visibleOptions.slice(e+1).findIndex(function(s){return n.isValidOption(s)}):-1;return i>-1?i+e+1:e},findPrevOptionIndex:function(e){var n=this,i=e>0?rt(this.visibleOptions.slice(0,e),function(s){return n.isValidOption(s)}):-1;return i>-1?i:e},findSelectedOptionIndex:function(){var e=this;return this.$filled?this.visibleOptions.findIndex(function(n){return e.isValidSelectedOption(n)}):-1},findFirstFocusedOptionIndex:function(){var e=this.findSelectedOptionIndex();return e<0?this.findFirstOptionIndex():e},findLastFocusedOptionIndex:function(){var e=this.findSelectedOptionIndex();return e<0?this.findLastOptionIndex():e},search:function(e,n,i){n!=null&&(i==="input"&&n.trim().length===0||(this.searching=!0,this.$emit("complete",{originalEvent:e,query:n})))},removeOption:function(e,n){var i=this,s=this.d_value[n],o=this.d_value.filter(function(c,p){return p!==n}).map(function(c){return i.getOptionValue(c)});this.updateModel(e,o),this.$emit("item-unselect",{originalEvent:e,value:s}),this.$emit("option-unselect",{originalEvent:e,value:s}),this.dirty=!0,ie(this.multiple?this.$refs.focusInput:this.$refs.focusInput.$el)},changeFocusedOptionIndex:function(e,n){this.focusedOptionIndex!==n&&(this.focusedOptionIndex=n,this.scrollInView(),this.selectOnFocus&&this.onOptionSelect(e,this.visibleOptions[n],!1))},scrollInView:function(){var e=this,n=arguments.length>0&&arguments[0]!==void 0?arguments[0]:-1;this.$nextTick(function(){var i=n!==-1?"".concat(e.$id,"_").concat(n):e.focusedOptionId,s=an(e.list,'li[id="'.concat(i,'"]'));s?s.scrollIntoView&&s.scrollIntoView({block:"nearest",inline:"start"}):e.virtualScrollerDisabled||e.virtualScroller&&e.virtualScroller.scrollToIndex(n!==-1?n:e.focusedOptionIndex)})},autoUpdateModel:function(){this.selectOnFocus&&this.autoOptionFocus&&!this.$filled&&(this.focusedOptionIndex=this.findFirstFocusedOptionIndex(),this.onOptionSelect(null,this.visibleOptions[this.focusedOptionIndex],!1))},updateModel:function(e,n){this.writeValue(n,e),this.$emit("change",{originalEvent:e,value:n})},flatOptions:function(e){var n=this;return(e||[]).reduce(function(i,s,o){i.push({optionGroup:s,group:!0,index:o});var c=n.getOptionGroupChildren(s);return c&&c.forEach(function(p){return i.push(p)}),i},[])},overlayRef:function(e){this.overlay=e},listRef:function(e,n){this.list=e,n&&n(e)},virtualScrollerRef:function(e){this.virtualScroller=e},findNextSelectedOptionIndex:function(e){var n=this,i=this.$filled&&e<this.visibleOptions.length-1?this.visibleOptions.slice(e+1).findIndex(function(s){return n.isValidSelectedOption(s)}):-1;return i>-1?i+e+1:-1},findPrevSelectedOptionIndex:function(e){var n=this,i=this.$filled&&e>0?rt(this.visibleOptions.slice(0,e),function(s){return n.isValidSelectedOption(s)}):-1;return i>-1?i:-1},findNearestSelectedOptionIndex:function(e){var n=arguments.length>1&&arguments[1]!==void 0?arguments[1]:!1,i=-1;return this.$filled&&(n?(i=this.findPrevSelectedOptionIndex(e),i=i===-1?this.findNextSelectedOptionIndex(e):i):(i=this.findNextSelectedOptionIndex(e),i=i===-1?this.findPrevSelectedOptionIndex(e):i)),i>-1?i:e}},computed:{visibleOptions:function(){return this.optionGroupLabel?this.flatOptions(this.suggestions):this.suggestions||[]},inputValue:function(){if(this.$filled)if(Oe(this.d_value)==="object"){var e=this.getOptionLabel(this.d_value);return e??this.d_value}else return this.d_value;else return""},hasSelectedOption:function(){return this.$filled},equalityKey:function(){return this.dataKey},searchResultMessageText:function(){return ge(this.visibleOptions)&&this.overlayVisible?this.searchMessageText.replaceAll("{0}",this.visibleOptions.length):this.emptySearchMessageText},searchMessageText:function(){return this.searchMessage||this.$primevue.config.locale.searchMessage||""},emptySearchMessageText:function(){return this.emptySearchMessage||this.$primevue.config.locale.emptySearchMessage||""},selectionMessageText:function(){return this.selectionMessage||this.$primevue.config.locale.selectionMessage||""},emptySelectionMessageText:function(){return this.emptySelectionMessage||this.$primevue.config.locale.emptySelectionMessage||""},selectedMessageText:function(){return this.$filled?this.selectionMessageText.replaceAll("{0}",this.multiple?this.d_value.length:"1"):this.emptySelectionMessageText},listAriaLabel:function(){return this.$primevue.config.locale.aria?this.$primevue.config.locale.aria.listLabel:void 0},focusedOptionId:function(){return this.focusedOptionIndex!==-1?"".concat(this.$id,"_").concat(this.focusedOptionIndex):null},focusedMultipleOptionId:function(){return this.focusedMultipleOptionIndex!==-1?"".concat(this.$id,"_multiple_option_").concat(this.focusedMultipleOptionIndex):null},isClearIconVisible:function(){return this.showClear&&this.$filled&&!this.disabled&&!this.loading},ariaSetSize:function(){var e=this;return this.visibleOptions.filter(function(n){return!e.isOptionGroup(n)}).length},virtualScrollerDisabled:function(){return!this.virtualScrollerOptions},panelId:function(){return this.$id+"_panel"},containerDataP:function(){return ve({fluid:this.$fluid})},overlayDataP:function(){return ve(Ut({},"portal-"+this.appendTo,"portal-"+this.appendTo))},inputMultipleDataP:function(){return ve(Ut({invalid:this.$invalid,disabled:this.disabled,focus:this.focused,fluid:this.$fluid,filled:this.$variant==="filled",empty:!this.$filled},this.size,this.size))}},components:{InputText:yt,VirtualScroller:yn,Portal:vt,Chip:hn,ChevronDownIcon:fn,SpinnerIcon:sn,TimesIcon:et},directives:{ripple:gt}};function Fe(t){"@babel/helpers - typeof";return Fe=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Fe(t)}function Wt(t,e){var n=Object.keys(t);if(Object.getOwnPropertySymbols){var i=Object.getOwnPropertySymbols(t);e&&(i=i.filter(function(s){return Object.getOwnPropertyDescriptor(t,s).enumerable})),n.push.apply(n,i)}return n}function Gt(t){for(var e=1;e<arguments.length;e++){var n=arguments[e]!=null?arguments[e]:{};e%2?Wt(Object(n),!0).forEach(function(i){es(t,i,n[i])}):Object.getOwnPropertyDescriptors?Object.defineProperties(t,Object.getOwnPropertyDescriptors(n)):Wt(Object(n)).forEach(function(i){Object.defineProperty(t,i,Object.getOwnPropertyDescriptor(n,i))})}return t}function es(t,e,n){return(e=ts(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function ts(t){var e=ns(t,"string");return Fe(e)=="symbol"?e:e+""}function ns(t,e){if(Fe(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Fe(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var is=["data-p"],os=["aria-activedescendant","data-p-has-dropdown","data-p"],ss=["id","aria-label","aria-setsize","aria-posinset"],as=["id","placeholder","tabindex","disabled","aria-label","aria-labelledby","aria-expanded","aria-controls","aria-activedescendant","aria-invalid"],rs=["data-p-has-dropdown"],ls=["disabled","aria-expanded","aria-controls"],us=["id","data-p"],ds=["id","aria-label"],cs=["id"],ps=["id","aria-label","aria-selected","aria-disabled","aria-setsize","aria-posinset","onClick","onMousemove","data-p-selected","data-p-focused","data-p-disabled"];function fs(t,e,n,i,s,o){var c=re("InputText"),p=re("TimesIcon"),m=re("Chip"),g=re("SpinnerIcon"),h=re("VirtualScroller"),y=re("Portal"),S=mt("ripple");return r(),d("div",w({ref:"container",class:t.cx("root"),style:t.sx("root"),onClick:e[11]||(e[11]=function(){return o.onContainerClick&&o.onContainerClick.apply(o,arguments)}),"data-p":o.containerDataP},t.ptmi("root")),[t.multiple?b("",!0):(r(),W(c,{key:0,ref:"focusInput",id:t.inputId,type:"text",name:t.$formName,class:ee([t.cx("pcInputText"),t.inputClass]),style:Vn(t.inputStyle),defaultValue:o.inputValue,placeholder:t.placeholder,tabindex:t.disabled?-1:t.tabindex,fluid:t.$fluid,disabled:t.disabled,size:t.size,invalid:t.invalid,variant:t.variant,autocomplete:"off",role:"combobox","aria-label":t.ariaLabel,"aria-labelledby":t.ariaLabelledby,"aria-haspopup":"listbox","aria-autocomplete":"list","aria-expanded":s.overlayVisible,"aria-controls":s.overlayVisible?o.panelId:void 0,"aria-activedescendant":s.focused?o.focusedOptionId:void 0,onFocus:o.onFocus,onBlur:o.onBlur,onKeydown:o.onKeyDown,onInput:o.onInput,onChange:o.onChange,unstyled:t.unstyled,"data-p-has-dropdown":t.dropdown,pt:t.ptm("pcInputText")},null,8,["id","name","class","style","defaultValue","placeholder","tabindex","fluid","disabled","size","invalid","variant","aria-label","aria-labelledby","aria-expanded","aria-controls","aria-activedescendant","onFocus","onBlur","onKeydown","onInput","onChange","unstyled","data-p-has-dropdown","pt"])),o.isClearIconVisible?_(t.$slots,"clearicon",{key:1,class:ee(t.cx("clearIcon")),clearCallback:o.onClearClick},function(){return[F(p,w({class:[t.cx("clearIcon")],onClick:o.onClearClick},t.ptm("clearIcon")),null,16,["class","onClick"])]}):b("",!0),t.multiple?(r(),d("ul",w({key:2,ref:"multiContainer",class:t.cx("inputMultiple"),tabindex:"-1",role:"listbox","aria-orientation":"horizontal","aria-activedescendant":s.focused?o.focusedMultipleOptionId:void 0,onFocus:e[5]||(e[5]=function(){return o.onMultipleContainerFocus&&o.onMultipleContainerFocus.apply(o,arguments)}),onBlur:e[6]||(e[6]=function(){return o.onMultipleContainerBlur&&o.onMultipleContainerBlur.apply(o,arguments)}),onKeydown:e[7]||(e[7]=function(){return o.onMultipleContainerKeyDown&&o.onMultipleContainerKeyDown.apply(o,arguments)}),"data-p-has-dropdown":t.dropdown,"data-p":o.inputMultipleDataP},t.ptm("inputMultiple")),[(r(!0),d(J,null,ae(t.d_value,function(C,I){return r(),d("li",w({key:"".concat(I,"_").concat(o.getOptionLabel(C)),id:t.$id+"_multiple_option_"+I,class:t.cx("chipItem",{i:I}),role:"option","aria-label":o.getOptionLabel(C),"aria-selected":!0,"aria-setsize":t.d_value.length,"aria-posinset":I+1},{ref_for:!0},t.ptm("chipItem")),[_(t.$slots,"chip",w({class:t.cx("pcChip"),value:C,index:I,removeCallback:function(P){return o.removeOption(P,I)}},{ref_for:!0},t.ptm("pcChip")),function(){return[F(m,{class:ee(t.cx("pcChip")),label:o.getOptionLabel(C),removeIcon:t.chipIcon||t.removeTokenIcon,removable:"",unstyled:t.unstyled,onRemove:function(P){return o.removeOption(P,I)},"data-p-focused":s.focusedMultipleOptionIndex===I,pt:t.ptm("pcChip")},{removeicon:ne(function(){return[_(t.$slots,t.$slots.chipicon?"chipicon":"removetokenicon",{class:ee(t.cx("chipIcon")),index:I,removeCallback:function(P){return o.removeOption(P,I)}})]}),_:2},1032,["class","label","removeIcon","unstyled","onRemove","data-p-focused","pt"])]})],16,ss)}),128)),f("li",w({class:t.cx("inputChip"),role:"option"},t.ptm("inputChip")),[f("input",w({ref:"focusInput",id:t.inputId,type:"text",style:t.inputStyle,class:t.inputClass,placeholder:t.placeholder,tabindex:t.disabled?-1:t.tabindex,disabled:t.disabled,autocomplete:"off",role:"combobox","aria-label":t.ariaLabel,"aria-labelledby":t.ariaLabelledby,"aria-haspopup":"listbox","aria-autocomplete":"list","aria-expanded":s.overlayVisible,"aria-controls":t.$id+"_list","aria-activedescendant":s.focused?o.focusedOptionId:void 0,"aria-invalid":t.invalid||void 0,onFocus:e[0]||(e[0]=function(){return o.onFocus&&o.onFocus.apply(o,arguments)}),onBlur:e[1]||(e[1]=function(){return o.onBlur&&o.onBlur.apply(o,arguments)}),onKeydown:e[2]||(e[2]=function(){return o.onKeyDown&&o.onKeyDown.apply(o,arguments)}),onInput:e[3]||(e[3]=function(){return o.onInput&&o.onInput.apply(o,arguments)}),onChange:e[4]||(e[4]=function(){return o.onChange&&o.onChange.apply(o,arguments)})},t.ptm("input")),null,16,as)],16)],16,os)):b("",!0),s.searching||t.loading?_(t.$slots,t.$slots.loader?"loader":"loadingicon",{key:3,class:ee(t.cx("loader"))},function(){return[t.loader||t.loadingIcon?(r(),d("i",w({key:0,class:["pi-spin",t.cx("loader"),t.loader,t.loadingIcon],"aria-hidden":"true","data-p-has-dropdown":t.dropdown},t.ptm("loader")),null,16,rs)):t.loading?(r(),W(g,w({key:1,class:t.cx("loader"),spin:"","aria-hidden":"true","data-p-has-dropdown":t.dropdown},t.ptm("loader")),null,16,["class","data-p-has-dropdown"])):b("",!0)]}):b("",!0),_(t.$slots,t.$slots.dropdown?"dropdown":"dropdownbutton",{toggleCallback:function(I){return o.onDropdownClick(I)}},function(){return[t.dropdown?(r(),d("button",w({key:0,ref:"dropdownButton",type:"button",class:[t.cx("dropdown"),t.dropdownClass],disabled:t.disabled,"aria-haspopup":"listbox","aria-expanded":s.overlayVisible,"aria-controls":o.panelId,onClick:e[8]||(e[8]=function(){return o.onDropdownClick&&o.onDropdownClick.apply(o,arguments)})},t.ptm("dropdown")),[_(t.$slots,"dropdownicon",{class:ee(t.dropdownIcon)},function(){return[(r(),W(Ie(t.dropdownIcon?"span":"ChevronDownIcon"),w({class:t.dropdownIcon},t.ptm("dropdownIcon")),null,16,["class"]))]})],16,ls)):b("",!0)]}),t.typeahead?(r(),d("span",w({key:4,role:"status","aria-live":"polite",class:"p-hidden-accessible"},t.ptm("hiddenSearchResult"),{"data-p-hidden-accessible":!0}),v(o.searchResultMessageText),17)):b("",!0),F(y,{appendTo:t.appendTo},{default:ne(function(){return[F(ht,w({name:"p-anchored-overlay",onEnter:o.onOverlayEnter,onAfterEnter:o.onOverlayAfterEnter,onLeave:o.onOverlayLeave,onAfterLeave:o.onOverlayAfterLeave},t.ptm("transition")),{default:ne(function(){return[s.overlayVisible?(r(),d("div",w({key:0,ref:o.overlayRef,id:o.panelId,class:[t.cx("overlay"),t.panelClass,t.overlayClass],style:Gt(Gt({},t.panelStyle),t.overlayStyle),onClick:e[9]||(e[9]=function(){return o.onOverlayClick&&o.onOverlayClick.apply(o,arguments)}),onKeydown:e[10]||(e[10]=function(){return o.onOverlayKeyDown&&o.onOverlayKeyDown.apply(o,arguments)}),"data-p":o.overlayDataP},t.ptm("overlay")),[_(t.$slots,"header",{value:t.d_value,suggestions:o.visibleOptions}),f("div",w({class:t.cx("listContainer"),style:{"max-height":o.virtualScrollerDisabled?t.scrollHeight:""}},t.ptm("listContainer")),[F(h,w({ref:o.virtualScrollerRef},t.virtualScrollerOptions,{style:{height:t.scrollHeight},items:o.visibleOptions,tabindex:-1,disabled:o.virtualScrollerDisabled,pt:t.ptm("virtualScroller")}),Tn({content:ne(function(C){var I=C.styleClass,$=C.contentRef,P=C.items,A=C.getItemOptions,E=C.contentStyle,N=C.itemSize;return[f("ul",w({ref:function(D){return o.listRef(D,$)},id:t.$id+"_list",class:[t.cx("list"),I],style:E,role:"listbox","aria-label":o.listAriaLabel},t.ptm("list")),[(r(!0),d(J,null,ae(P,function(O,D){return r(),d(J,{key:o.getOptionRenderKey(O,o.getOptionIndex(D,A))},[o.isOptionGroup(O)?(r(),d("li",w({key:0,id:t.$id+"_"+o.getOptionIndex(D,A),style:{height:N?N+"px":void 0},class:t.cx("optionGroup"),role:"option"},{ref_for:!0},t.ptm("optionGroup")),[_(t.$slots,"optiongroup",{option:O.optionGroup,index:o.getOptionIndex(D,A)},function(){return[B(v(o.getOptionGroupLabel(O.optionGroup)),1)]})],16,cs)):Ce((r(),d("li",w({key:1,id:t.$id+"_"+o.getOptionIndex(D,A),style:{height:N?N+"px":void 0},class:t.cx("option",{option:O,i:D,getItemOptions:A}),role:"option","aria-label":o.getOptionLabel(O),"aria-selected":o.isSelected(O),"aria-disabled":o.isOptionDisabled(O),"aria-setsize":o.ariaSetSize,"aria-posinset":o.getAriaPosInset(o.getOptionIndex(D,A)),onClick:function(x){return o.onOptionSelect(x,O)},onMousemove:function(x){return o.onOptionMouseMove(x,o.getOptionIndex(D,A))},"data-p-selected":o.isSelected(O),"data-p-focused":s.focusedOptionIndex===o.getOptionIndex(D,A),"data-p-disabled":o.isOptionDisabled(O)},{ref_for:!0},o.getPTOptions(O,A,D,"option")),[_(t.$slots,"option",{option:O,index:o.getOptionIndex(D,A)},function(){return[B(v(o.getOptionLabel(O)),1)]})],16,ps)),[[S]])],64)}),128)),t.showEmptyMessage&&(!P||P&&P.length===0)?(r(),d("li",w({key:0,class:t.cx("emptyMessage"),role:"option"},t.ptm("emptyMessage")),[_(t.$slots,"empty",{},function(){return[B(v(o.searchResultMessageText),1)]})],16)):b("",!0)],16,ds)]}),_:2},[t.$slots.loader?{name:"loader",fn:ne(function(C){var I=C.options;return[_(t.$slots,"loader",{options:I})]}),key:"0"}:void 0]),1040,["style","items","disabled","pt"])],16),_(t.$slots,"footer",{value:t.d_value,suggestions:o.visibleOptions}),f("span",w({role:"status","aria-live":"polite",class:"p-hidden-accessible"},t.ptm("hiddenSelectedMessage"),{"data-p-hidden-accessible":!0}),v(o.selectedMessageText),17)],16,us)):b("",!0)]}),_:3},16,["onEnter","onAfterEnter","onLeave","onAfterLeave"])]}),_:3},8,["appendTo"])],16,is)}bn.render=fs;function we(t){return t===void 0?!0:typeof t=="string"?t.trim()==="":!1}function pe(t){return t===void 0?"":typeof t=="string"?t:JSON.stringify(t)}function ms(t,e){if(!e||e==="string"||t.trim()==="")return t;let n;try{n=JSON.parse(t)}catch{throw new Error(`Enter a valid ${e} as JSON`)}if(!(e==="array"?Array.isArray(n):e==="object"?n!==null&&typeof n=="object"&&!Array.isArray(n):e==="integer"?typeof n=="number"&&Number.isInteger(n):typeof n===e))throw new Error(`Enter a valid ${e} as JSON`);return n}const hs={class:"req-value"},gs={class:"req-value-option-main"},vs={class:"mono"},ys={class:"req-value-option-meta"},bs={key:2,role:"alert",class:"req-value-error"},ws=Ke({__name:"RequirementValueInput",props:{modelValue:{type:[String,Number,Boolean,Array,Object]},requirement:{},placeholder:{},disabled:{type:Boolean}},emits:["update:model-value","validity","commit"],setup(t,{emit:e}){const n=t,i=e,s=rn(),o=U(pe(n.modelValue)),c=U([]),p=U(null),m=U(!1);let g=0,h,y=pe(n.modelValue),S=y,C=!1;en(()=>n.modelValue,L=>{const x=pe(L);o.value=x,x!==S&&(y=x,S=x,C=!1)});const I=Z(()=>!!n.requirement.expected_type),$=Z(()=>{const L=(n.requirement.suggestions||[]).filter(k=>typeof k.value=="string"&&k.value!=="").map(k=>({value:k.value,label:k.label||String(k.value),source:k.source||"plan",kind:k.kind})),x=new Set(L.map(k=>k.value)),V=n.requirement.expected_kind,G=c.value.filter(k=>!V||k.kind===V||x.has(k.id)).map(k=>({value:k.id,label:k.meta?.title||k.id,source:"registry",kind:k.kind})),R=new Set;return[...L,...G].filter(k=>R.has(k.value)?!1:(R.add(k.value),!0)).slice(0,80)});function P(L){o.value=L;try{const x=ms(L,n.requirement.expected_type);S=pe(x),C=S!==y,p.value=null,i("validity",!0),i("update:model-value",x)}catch(x){p.value=x instanceof Error?x.message:"Invalid requirement value",i("validity",!1)}I.value||(h&&clearTimeout(h),h=setTimeout(()=>{A()},180))}async function A(){if(I.value)return;const L=++g;m.value=!0,p.value=null;try{const x=await si(s,{query:o.value.trim()||void 0,limit:80});L===g&&(c.value=x.entries||[])}catch(x){if(L!==g)return;c.value=[],p.value=x instanceof Error?x.message:"Registry search failed"}finally{L===g&&(m.value=!1)}}function E(){n.disabled||p.value||!C||(y=S,C=!1,i("commit"))}function N(L){n.disabled||P(typeof L=="string"?L:L.value)}function O(L){N(L.value),E()}function D(L){L.target instanceof Element&&L.target.getAttribute("aria-expanded")==="true"&&L.stopPropagation()}return Bn(()=>{g+=1,h&&clearTimeout(h)}),(L,x)=>(r(),d("div",hs,[I.value?(r(),W(H(yt),{key:0,"model-value":o.value,class:"req-value-input mono","aria-label":t.requirement.parameter_name,"aria-invalid":!!p.value,disabled:t.disabled,placeholder:t.placeholder||`Enter ${t.requirement.expected_type}`,"onUpdate:modelValue":x[0]||(x[0]=V=>P(V||"")),onChange:E,onBlur:E,onKeydown:at(Fn(E,["prevent"]),["enter"])},null,8,["model-value","aria-label","aria-invalid","disabled","placeholder","onKeydown"])):(r(),W(H(bn),{key:1,"model-value":o.value,suggestions:$.value,"option-label":"value",dropdown:"","complete-on-focus":"",delay:0,"min-length":0,loading:m.value,disabled:t.disabled,placeholder:t.placeholder||"Search registry or type value","input-props":{"aria-label":t.requirement.parameter_name},"input-class":"req-value-input mono",pt:{option:{class:"req-value-option"},dropdown:{"aria-label":"Show requirement candidates"}},"onUpdate:modelValue":N,onComplete:A,onOptionSelect:O,onChange:E,onBlur:E,onKeydown:[at(E,["enter"]),at(D,["esc"])]},{option:ne(({option:V})=>[f("span",gs,[f("span",null,v(V.label),1),f("span",vs,v(V.value),1),f("span",ys,v(V.kind||V.source),1)])]),_:1},8,["model-value","suggestions","loading","disabled","placeholder","input-props"])),p.value?(r(),d("p",bs,v(p.value),1)):b("",!0)]))}}),Zt=ln(ws,[["__scopeId","data-v-4d356663"]]),Cs={key:0,class:"mt-1 text-[11px]",style:{color:"var(--p-text-color)"}},Ss={class:"mono"},Is={class:"flex gap-2"},Os={key:1,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},ks={key:2,role:"alert",class:"mt-1 text-[10px]",style:{color:"var(--p-danger-500)"}},Yt=Ke({__name:"RequirementResolution",props:{requirement:{},suggestion:{}},emits:["accept","reject","edit"],setup(t){return(e,n)=>(r(),d(J,null,[t.suggestion?(r(),d("div",Cs,[n[3]||(n[3]=f("span",{class:"font-semibold"},"AI",-1)),n[4]||(n[4]=B(" · Pending review: ",-1)),f("span",Ss,v(H(pe)(t.suggestion.value)),1),f("p",null,v(t.suggestion.choice_reason),1),f("div",Is,[f("button",{type:"button",class:"ghost-sm",onClick:n[0]||(n[0]=i=>e.$emit("accept"))},"Accept suggestion"),f("button",{type:"button",class:"ghost-sm",onClick:n[1]||(n[1]=i=>e.$emit("reject"))},"Reject suggestion"),f("button",{type:"button",class:"ghost-sm",onClick:n[2]||(n[2]=i=>e.$emit("edit"))},"Edit suggestion")])])):t.requirement.choice_reason?(r(),d("p",Os,[n[5]||(n[5]=f("span",{class:"font-semibold"},"AI",-1)),B(" · Model suggestion (accepted): "+v(t.requirement.choice_reason),1)])):b("",!0),t.requirement.resolution_error?(r(),d("p",ks,v(t.requirement.resolution_error.code)+": "+v(t.requirement.resolution_error.message)+" Choose a value manually. ",1)):b("",!0)],64))}});var xs=`
    .p-message {
        display: grid;
        grid-template-rows: 1fr;
        border-radius: dt('message.border.radius');
        outline-width: dt('message.border.width');
        outline-style: solid;
    }

    .p-message-content-wrapper {
        min-height: 0;
    }

    .p-message-content {
        display: flex;
        align-items: center;
        padding: dt('message.content.padding');
        gap: dt('message.content.gap');
    }

    .p-message-icon {
        flex-shrink: 0;
    }

    .p-message-close-button {
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
        margin-inline-start: auto;
        overflow: hidden;
        position: relative;
        width: dt('message.close.button.width');
        height: dt('message.close.button.height');
        border-radius: dt('message.close.button.border.radius');
        background: transparent;
        transition:
            background dt('message.transition.duration'),
            color dt('message.transition.duration'),
            outline-color dt('message.transition.duration'),
            box-shadow dt('message.transition.duration'),
            opacity 0.3s;
        outline-color: transparent;
        color: inherit;
        padding: 0;
        border: none;
        cursor: pointer;
        user-select: none;
    }

    .p-message-close-icon {
        font-size: dt('message.close.icon.size');
        width: dt('message.close.icon.size');
        height: dt('message.close.icon.size');
    }

    .p-message-close-button:focus-visible {
        outline-width: dt('message.close.button.focus.ring.width');
        outline-style: dt('message.close.button.focus.ring.style');
        outline-offset: dt('message.close.button.focus.ring.offset');
    }

    .p-message-info {
        background: dt('message.info.background');
        outline-color: dt('message.info.border.color');
        color: dt('message.info.color');
        box-shadow: dt('message.info.shadow');
    }

    .p-message-info .p-message-close-button:focus-visible {
        outline-color: dt('message.info.close.button.focus.ring.color');
        box-shadow: dt('message.info.close.button.focus.ring.shadow');
    }

    .p-message-info .p-message-close-button:hover {
        background: dt('message.info.close.button.hover.background');
    }

    .p-message-info.p-message-outlined {
        color: dt('message.info.outlined.color');
        outline-color: dt('message.info.outlined.border.color');
    }

    .p-message-info.p-message-simple {
        color: dt('message.info.simple.color');
    }

    .p-message-success {
        background: dt('message.success.background');
        outline-color: dt('message.success.border.color');
        color: dt('message.success.color');
        box-shadow: dt('message.success.shadow');
    }

    .p-message-success .p-message-close-button:focus-visible {
        outline-color: dt('message.success.close.button.focus.ring.color');
        box-shadow: dt('message.success.close.button.focus.ring.shadow');
    }

    .p-message-success .p-message-close-button:hover {
        background: dt('message.success.close.button.hover.background');
    }

    .p-message-success.p-message-outlined {
        color: dt('message.success.outlined.color');
        outline-color: dt('message.success.outlined.border.color');
    }

    .p-message-success.p-message-simple {
        color: dt('message.success.simple.color');
    }

    .p-message-warn {
        background: dt('message.warn.background');
        outline-color: dt('message.warn.border.color');
        color: dt('message.warn.color');
        box-shadow: dt('message.warn.shadow');
    }

    .p-message-warn .p-message-close-button:focus-visible {
        outline-color: dt('message.warn.close.button.focus.ring.color');
        box-shadow: dt('message.warn.close.button.focus.ring.shadow');
    }

    .p-message-warn .p-message-close-button:hover {
        background: dt('message.warn.close.button.hover.background');
    }

    .p-message-warn.p-message-outlined {
        color: dt('message.warn.outlined.color');
        outline-color: dt('message.warn.outlined.border.color');
    }

    .p-message-warn.p-message-simple {
        color: dt('message.warn.simple.color');
    }

    .p-message-error {
        background: dt('message.error.background');
        outline-color: dt('message.error.border.color');
        color: dt('message.error.color');
        box-shadow: dt('message.error.shadow');
    }

    .p-message-error .p-message-close-button:focus-visible {
        outline-color: dt('message.error.close.button.focus.ring.color');
        box-shadow: dt('message.error.close.button.focus.ring.shadow');
    }

    .p-message-error .p-message-close-button:hover {
        background: dt('message.error.close.button.hover.background');
    }

    .p-message-error.p-message-outlined {
        color: dt('message.error.outlined.color');
        outline-color: dt('message.error.outlined.border.color');
    }

    .p-message-error.p-message-simple {
        color: dt('message.error.simple.color');
    }

    .p-message-secondary {
        background: dt('message.secondary.background');
        outline-color: dt('message.secondary.border.color');
        color: dt('message.secondary.color');
        box-shadow: dt('message.secondary.shadow');
    }

    .p-message-secondary .p-message-close-button:focus-visible {
        outline-color: dt('message.secondary.close.button.focus.ring.color');
        box-shadow: dt('message.secondary.close.button.focus.ring.shadow');
    }

    .p-message-secondary .p-message-close-button:hover {
        background: dt('message.secondary.close.button.hover.background');
    }

    .p-message-secondary.p-message-outlined {
        color: dt('message.secondary.outlined.color');
        outline-color: dt('message.secondary.outlined.border.color');
    }

    .p-message-secondary.p-message-simple {
        color: dt('message.secondary.simple.color');
    }

    .p-message-contrast {
        background: dt('message.contrast.background');
        outline-color: dt('message.contrast.border.color');
        color: dt('message.contrast.color');
        box-shadow: dt('message.contrast.shadow');
    }

    .p-message-contrast .p-message-close-button:focus-visible {
        outline-color: dt('message.contrast.close.button.focus.ring.color');
        box-shadow: dt('message.contrast.close.button.focus.ring.shadow');
    }

    .p-message-contrast .p-message-close-button:hover {
        background: dt('message.contrast.close.button.hover.background');
    }

    .p-message-contrast.p-message-outlined {
        color: dt('message.contrast.outlined.color');
        outline-color: dt('message.contrast.outlined.border.color');
    }

    .p-message-contrast.p-message-simple {
        color: dt('message.contrast.simple.color');
    }

    .p-message-text {
        font-size: dt('message.text.font.size');
        font-weight: dt('message.text.font.weight');
    }

    .p-message-icon {
        font-size: dt('message.icon.size');
        width: dt('message.icon.size');
        height: dt('message.icon.size');
    }

    .p-message-sm .p-message-content {
        padding: dt('message.content.sm.padding');
    }

    .p-message-sm .p-message-text {
        font-size: dt('message.text.sm.font.size');
    }

    .p-message-sm .p-message-icon {
        font-size: dt('message.icon.sm.size');
        width: dt('message.icon.sm.size');
        height: dt('message.icon.sm.size');
    }

    .p-message-sm .p-message-close-icon {
        font-size: dt('message.close.icon.sm.size');
        width: dt('message.close.icon.sm.size');
        height: dt('message.close.icon.sm.size');
    }

    .p-message-lg .p-message-content {
        padding: dt('message.content.lg.padding');
    }

    .p-message-lg .p-message-text {
        font-size: dt('message.text.lg.font.size');
    }

    .p-message-lg .p-message-icon {
        font-size: dt('message.icon.lg.size');
        width: dt('message.icon.lg.size');
        height: dt('message.icon.lg.size');
    }

    .p-message-lg .p-message-close-icon {
        font-size: dt('message.close.icon.lg.size');
        width: dt('message.close.icon.lg.size');
        height: dt('message.close.icon.lg.size');
    }

    .p-message-outlined {
        background: transparent;
        outline-width: dt('message.outlined.border.width');
    }

    .p-message-simple {
        background: transparent;
        outline-color: transparent;
        box-shadow: none;
    }

    .p-message-simple .p-message-content {
        padding: dt('message.simple.content.padding');
    }

    .p-message-outlined .p-message-close-button:hover,
    .p-message-simple .p-message-close-button:hover {
        background: transparent;
    }

    .p-message-enter-active {
        animation: p-animate-message-enter 0.3s ease-out forwards;
        overflow: hidden;
    }

    .p-message-leave-active {
        animation: p-animate-message-leave 0.15s ease-in forwards;
        overflow: hidden;
    }

    @keyframes p-animate-message-enter {
        from {
            opacity: 0;
            grid-template-rows: 0fr;
        }
        to {
            opacity: 1;
            grid-template-rows: 1fr;
        }
    }

    @keyframes p-animate-message-leave {
        from {
            opacity: 1;
            grid-template-rows: 1fr;
        }
        to {
            opacity: 0;
            margin: 0;
            grid-template-rows: 0fr;
        }
    }
`,$s={root:function(e){var n=e.props;return["p-message p-component p-message-"+n.severity,{"p-message-outlined":n.variant==="outlined","p-message-simple":n.variant==="simple","p-message-sm":n.size==="small","p-message-lg":n.size==="large"}]},contentWrapper:"p-message-content-wrapper",content:"p-message-content",icon:"p-message-icon",text:"p-message-text",closeButton:"p-message-close-button",closeIcon:"p-message-close-icon"},zs=ye.extend({name:"message",style:xs,classes:$s}),Ls={name:"BaseMessage",extends:Ne,props:{severity:{type:String,default:"info"},closable:{type:Boolean,default:!1},life:{type:Number,default:null},icon:{type:String,default:void 0},closeIcon:{type:String,default:void 0},closeButtonProps:{type:null,default:null},size:{type:String,default:null},variant:{type:String,default:null}},style:zs,provide:function(){return{$pcMessage:this,$parentInstance:this}}};function Re(t){"@babel/helpers - typeof";return Re=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},Re(t)}function Xt(t,e,n){return(e=_s(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function _s(t){var e=Ps(t,"string");return Re(e)=="symbol"?e:e+""}function Ps(t,e){if(Re(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(Re(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var wn={name:"Message",extends:Ls,inheritAttrs:!1,emits:["close","life-end"],timeout:null,data:function(){return{visible:!0}},mounted:function(){var e=this;this.life&&setTimeout(function(){e.visible=!1,e.$emit("life-end")},this.life)},methods:{close:function(e){this.visible=!1,this.$emit("close",e)}},computed:{closeAriaLabel:function(){return this.$primevue.config.locale.aria?this.$primevue.config.locale.aria.close:void 0},dataP:function(){return ve(Xt(Xt({outlined:this.variant==="outlined",simple:this.variant==="simple"},this.severity,this.severity),this.size,this.size))}},directives:{ripple:gt},components:{TimesIcon:et}};function je(t){"@babel/helpers - typeof";return je=typeof Symbol=="function"&&typeof Symbol.iterator=="symbol"?function(e){return typeof e}:function(e){return e&&typeof Symbol=="function"&&e.constructor===Symbol&&e!==Symbol.prototype?"symbol":typeof e},je(t)}function Jt(t,e){var n=Object.keys(t);if(Object.getOwnPropertySymbols){var i=Object.getOwnPropertySymbols(t);e&&(i=i.filter(function(s){return Object.getOwnPropertyDescriptor(t,s).enumerable})),n.push.apply(n,i)}return n}function Qt(t){for(var e=1;e<arguments.length;e++){var n=arguments[e]!=null?arguments[e]:{};e%2?Jt(Object(n),!0).forEach(function(i){Es(t,i,n[i])}):Object.getOwnPropertyDescriptors?Object.defineProperties(t,Object.getOwnPropertyDescriptors(n)):Jt(Object(n)).forEach(function(i){Object.defineProperty(t,i,Object.getOwnPropertyDescriptor(n,i))})}return t}function Es(t,e,n){return(e=Ms(e))in t?Object.defineProperty(t,e,{value:n,enumerable:!0,configurable:!0,writable:!0}):t[e]=n,t}function Ms(t){var e=As(t,"string");return je(e)=="symbol"?e:e+""}function As(t,e){if(je(t)!="object"||!t)return t;var n=t[Symbol.toPrimitive];if(n!==void 0){var i=n.call(t,e);if(je(i)!="object")return i;throw new TypeError("@@toPrimitive must return a primitive value.")}return(e==="string"?String:Number)(t)}var Ds=["data-p"],Vs=["data-p"],Ts=["data-p"],Bs=["aria-label","data-p"],Fs=["data-p"];function Rs(t,e,n,i,s,o){var c=re("TimesIcon"),p=mt("ripple");return r(),W(ht,w({name:"p-message",appear:""},t.ptmi("transition")),{default:ne(function(){return[s.visible?(r(),d("div",w({key:0,class:t.cx("root"),role:"alert","aria-live":"assertive","aria-atomic":"true","data-p":o.dataP},t.ptm("root")),[f("div",w({class:t.cx("contentWrapper")},t.ptm("contentWrapper")),[t.$slots.container?_(t.$slots,"container",{key:0,closeCallback:o.close}):(r(),d("div",w({key:1,class:t.cx("content"),"data-p":o.dataP},t.ptm("content")),[_(t.$slots,"icon",{class:ee(t.cx("icon"))},function(){return[(r(),W(Ie(t.icon?"span":null),w({class:[t.cx("icon"),t.icon],"data-p":o.dataP},t.ptm("icon")),null,16,["class","data-p"]))]}),t.$slots.default?(r(),d("div",w({key:0,class:t.cx("text"),"data-p":o.dataP},t.ptm("text")),[_(t.$slots,"default")],16,Ts)):b("",!0),t.closable?Ce((r(),d("button",w({key:1,class:t.cx("closeButton"),"aria-label":o.closeAriaLabel,type:"button",onClick:e[0]||(e[0]=function(m){return o.close(m)}),"data-p":o.dataP},Qt(Qt({},t.closeButtonProps),t.ptm("closeButton"))),[_(t.$slots,"closeicon",{},function(){return[t.closeIcon?(r(),d("i",w({key:0,class:[t.cx("closeIcon"),t.closeIcon],"data-p":o.dataP},t.ptm("closeIcon")),null,16,Fs)):(r(),W(c,w({key:1,class:[t.cx("closeIcon"),t.closeIcon],"data-p":o.dataP},t.ptm("closeIcon")),null,16,["class","data-p"]))]})],16,Bs)),[[p]]):b("",!0)],16,Vs))],16)],16,Ds)):b("",!0)]}),_:3},16)}wn.render=Rs;const js={key:0},Ks={key:1},Hs={class:"whitespace-pre-wrap break-words text-[11px]"},qe=Ke({__name:"HubRequestError",props:{error:{}},setup(t){const e=t,n=Z(()=>typeof e.error=="string"?{message:e.error}:e.error);return(i,s)=>(r(),W(H(wn),{severity:"error",closable:!1,class:"mt-2"},{default:ne(()=>[n.value.code?(r(),d("span",js,v(n.value.code)+": ",1)):b("",!0),B(v(n.value.message)+" ",1),_(i.$slots,"default"),n.value.details!=null?(r(),d("details",Ks,[s[0]||(s[0]=f("summary",null,"Error details",-1)),f("pre",Hs,v(JSON.stringify(n.value.details,null,2)),1)])):b("",!0)]),_:3}))}}),Ns={class:"dialog-body"},Us=["for"],Ws=["id"],Gs=["for"],Zs=["id"],Ys={class:"field-hint"},Xs={key:0,class:"mono"},Js={class:"mt-3 flex items-center justify-between gap-2 text-[10px]",style:{color:"var(--p-text-muted-color)"}},Qs={key:0},qs={key:1},ea={class:"text-success-500"},ta={class:"text-warn-500"},na={key:2},ia={class:"flex items-center gap-2"},oa=["disabled"],sa=["disabled"],aa={key:1,role:"status",class:"field-hint"},ra={key:2,class:"tree"},la={class:"tree-indent"},ua={key:0,class:"tree-branch"},da=["title"],ca={class:"tree-ver mono"},pa={key:0,class:"tree-role"},fa=["title"],ma={key:3,class:"legend"},ha={key:4,class:"mt-3 mb-3"},ga={class:"form-label flex items-center gap-1.5"},va={class:"dim"},ya={class:"space-y-2"},ba={class:"flex items-center gap-2 mb-1"},wa={class:"mono text-[11px]",style:{color:"var(--p-text-color)"}},Ca={key:0,class:"text-[9px]",style:{color:"var(--p-warn-500)"}},Sa={key:1,class:"text-[9px]",style:{color:"var(--p-danger-500)"}},Ia={key:2,class:"text-[9px]",style:{color:"var(--p-text-muted-color)"}},Oa={key:3,class:"text-[9px]",style:{color:"var(--p-text-muted-color)"}},ka={key:4,class:"text-[9px]",style:{color:"var(--p-text-muted-color)"}},xa={key:0,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},$a={class:"mono"},za={key:1,class:"mt-1 text-[10px]",style:{color:"var(--p-danger-500)"}},La={key:2,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},_a={key:3,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},Pa={key:5,class:"mt-3 mb-3"},Ea={class:"form-label flex items-center gap-1.5"},Ma={class:"dim"},Aa={class:"space-y-2"},Da={class:"flex items-center gap-2 mb-1"},Va={class:"mono text-[11px]",style:{color:"var(--p-text-color)"}},Ta={key:0,class:"text-[9px]",style:{color:"var(--p-danger-500)"}},Ba={key:1,class:"text-[9px]",style:{color:"var(--p-text-muted-color)"}},Fa={key:0,class:"mt-1 text-[10px]",style:{color:"var(--p-danger-500)"}},Ra={key:1,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},ja={class:"mono"},Ka={key:2,class:"mt-1 text-[10px]",style:{color:"var(--p-text-muted-color)"}},Ha={key:6,class:"mt-3 mb-3 text-[11px]",style:{color:"var(--p-text-muted-color)"}},Na={class:"form-check"},Ua={class:"scan-panel"},Wa={class:"scan-head"},Ga={class:"scan-title"},Za={key:0,class:"scan-state"},Ya={key:1,class:"scan-summary"},Xa={class:"scan-summary-line"},Ja={class:"mono dim"},Qa={key:0,class:"scan-modules"},qa={class:"mono scan-module-name"},er={class:"mono dim"},tr={key:1,class:"scan-findings"},nr={class:"scan-finding-title"},ir={class:"mono dim"},or={key:0,class:"mono scan-finding-location"},sr={key:1,class:"scan-finding-detail"},ar={key:2,class:"scan-state skipped"},rr={key:3,class:"scan-state"},lr={class:"scan-actions"},ur=["disabled"],dr=["disabled"],cr={key:7,class:"mt-2 px-2 py-1.5 rounded text-[11px] bg-danger-500/15 text-danger-500"},pr={class:"flex justify-end gap-2 mt-4"},fr=["disabled"],mr=["disabled"],hr=Ke({__name:"HubInstallDialog",props:{modelValue:{type:Boolean},component:{},initialVersion:{}},emits:["update:modelValue","installed"],setup(t,{emit:e}){const n=t,i=e,s=rn(),o=Mt(),c=Mt(),p=U(""),m=U(""),g=U(!1),h=U(!0),y=U(!1),S=U(null),C=U(!1),I=U(null),$=U(null),P=U(!1);let A=0;const E=he(null),N=he(null),O=U(!1),D=U(!1),L=U(null),x=he([]),V=he({}),G=he({}),R=he({}),k=he({}),Y=U({}),te=U(!1),oe=U(null);let j=0;function X(){j+=1,te.value=!1,O.value=!1,D.value=!1,R.value={},oe.value=null,Lt()}const de=U({});en(()=>n.modelValue,u=>{u?tt():X()});function tt(){X(),k.value={},Y.value={},p.value=n.initialVersion||"",m.value="",g.value=!1,h.value=!0,y.value=!1,S.value=null,Lt(),E.value=null,N.value=null,L.value=null,x.value=[],V.value={},G.value={},D.value=!1,zn(),le()}function fe(){y.value||(X(),i("update:modelValue",!1))}function K(u){return(u.parameter_name||u.full_id||u.name||"").trim()}const bt=Z(()=>{const u=new Set;for(const l of E.value?.graph||[])(l.depth??0)===0&&u.add(l.module);return u});function ke(u){return u.module&&bt.value.size?bt.value.has(u.module):u.transitive!==void 0?!u.transitive:(u.depth??0)===0}const Ue=Z(()=>x.value.filter(ke)),We=Z(()=>x.value.filter(u=>!ke(u)));function xe(u){return!!u.missing||!!u.invalid}const be=Z(()=>We.value.filter(xe)),Ge=Z(()=>Ue.value.filter(xe).map(K));function Cn(u){return ke(u)?V.value:G.value}function $e(u){return Cn(u)[K(u)]??u.value??""}function nt(u,l){const a=K(u);a&&(pe($e(u))!==pe(l)&&X(),ke(u)?V.value={...V.value,[a]:l}:G.value={...G.value,[a]:l},Sn(a))}function Sn(u){const l={...k.value};delete l[u],k.value=l}function wt(u,l){Y.value[K(u)]=l,l||X()}function Ct(u){return u.expected_type?`Enter ${u.expected_type}${u.expected_type==="string"?"":" as JSON"}`:u.expected_kind?`Enter ${u.expected_kind} id or contract value`:"Enter registry id or contract value"}function In(){return g.value&&m.value.trim()||void 0}function On(){g.value=!0,X()}const St=Z(()=>E.value?.dependency?.id||"");function It(u){const l=Object.entries(u).filter(([,a])=>!we(a)).map(([a,z])=>({name:a,value:z}));return l.length?l:void 0}function kn(){return{component:n.component.trim(),version:p.value.trim()||void 0,namespace:In(),run_migrations:h.value,migration_policy:h.value?"up":"none",parameters:It(V.value),requirement_bindings:It(G.value)}}function Ot(u,l){return Object.fromEntries(Object.entries(u).filter(([a,z])=>l.has(a)&&!we(z)))}function xn(u,l){E.value=u,N.value=l,te.value=!0,x.value=u.requirements||[];const a=new Set(x.value.map(K));Y.value=Object.fromEntries(Object.entries(Y.value).filter(([z])=>a.has(z))),V.value=Ot(V.value,a),G.value=Ot(G.value,a)}const kt=Z(()=>x.value.filter(u=>we($e(u))&&(u.missing||u.value_source==="conflict"||u.suggestions?.length||u.expected_type)).map(u=>u.full_id||K(u))),Ze=Z(()=>Object.keys(R.value).length);async function $n(){const u=[...kt.value];if(!te.value||!N.value||!u.length)return;D.value=!0,oe.value=null;const l=j;try{const a=await pi(s,{...N.value,requirement_ids:u});if(l!==j)return;const z=new Set(u),Q={},ue=new Map(a.requirements.map(M=>[M.full_id||K(M),M]));x.value=x.value.map(M=>{const T=M.full_id||K(M),q=ue.get(T);return!z.has(T)||!q?M:(q.value_source==="llm"&&!q.invalid&&!we(q.value)&&(Q[K(M)]=q),{...M,resolution_error:q.resolution_error})}),R.value=Q,!Object.keys(Q).length&&!a.requirements.some(M=>M.resolution_error)&&(oe.value="No valid AI suggestion is available. Choose a value manually.")}catch(a){l===j&&(oe.value=Ee(a))}finally{l===j&&(D.value=!1)}}async function it(u){const l=u.map(T=>R.value[T]).filter(Boolean);if(!l.length)return;const a={...k.value},z={...R.value};for(const T of u)delete z[T];for(const T of l){const q=K(T);T.value!==void 0&&(ke(T)?V.value={...V.value,[q]:T.value}:G.value={...G.value,[q]:T.value},a[q]=T)}X(),k.value=a;const Q=le(),ue=j;if(await Q,ue!==j||!te.value)return;const M={};for(const T of x.value){const q=K(T),ce=z[q];!ce||T.expected_type!==ce.expected_type||T.expected_kind!==ce.expected_kind||we($e(T))&&(T.expected_kind&&!T.suggestions?.some(Je=>Je.value===ce.value)||(M[q]=ce))}R.value=M}function xt(u){const l={...R.value};delete l[K(u)],R.value=l}function $t(u){const l=R.value[K(u)];l?.value!==void 0&&nt(u,l.value)}function zt(u){return k.value[K(u)]||u}async function le(){if(!n.component.trim())return;X();const u=j;O.value=!0,L.value=null;const l=kn();try{const a=await ci(s,l);if(u!==j)return;xn(a,l)}catch(a){if(u!==j)return;E.value=null,N.value=null,te.value=!1,L.value=Ee(a)}finally{u===j&&(O.value=!1)}}async function zn(){try{const u=await li(s,{entries:!1,migrations:!1}),l={};for(const a of u.modules||[])a.name&&a.version&&(l[a.name]=a.version);for(const a of u.dependencies||[]){const z=a.component||a.name,Q=a.installed_version||a.version;z&&Q&&!l[z]&&(l[z]=Q)}de.value=l}catch(u){S.value=Ee(u),de.value={}}}function Lt(){A+=1,C.value=!1,I.value=null,$.value=null,P.value=!1}async function Ln(){const u=te.value?E.value:null;if(!u){I.value="Review a current install plan before scanning";return}C.value=!0,I.value=null,$.value=null,P.value=!1;const l=A+1;A=l;try{const a=await fi(s,u.install_payload);l===A&&($.value=a)}catch(a){if(l!==A)return;I.value=Ee(a)}finally{l===A&&(C.value=!1)}}function _n(){A+=1,C.value=!1,I.value=null,$.value=null,P.value=!0}const Pn=Z(()=>P.value||!!$.value),_t=Z(()=>!E.value||!te.value||E.value.applicable!==!0||Ze.value>0||Object.values(Y.value).includes(!1)||y.value||O.value||D.value||C.value||!Pn.value||Ge.value.length>0||be.value.length>0);function Pt(u){return(u||"pending").toString().toUpperCase()}function ot(u){const l=(u||"").toString().toLowerCase();return l==="clean"?"clean":l==="critical"?"critical":l==="warnings"||l==="warning"?"warnings":l==="error"?"error":"pending"}function En(u){return ot(u.severity)}const st=Z(()=>$.value?.modules||[]),Et=Z(()=>{const u=[];for(const l of st.value)for(const a of l.findings||[])u.push({...a,module_name:l.module});return u});async function Mn(){if(Ge.value.length){const l=Ge.value.length;S.value=`Configure required parameter${l===1?"":"s"}: ${Ge.value.join(", ")}`;return}if(be.value.length){const l=be.value[0];S.value=`Configure dependency requirement ${K(l)} of ${l.module} before installing`;return}const u=E.value;if(_t.value||!u){S.value="Review a valid current plan and confirm requirement suggestions before installing";return}y.value=!0,S.value=null;try{const l=await di(s,u.install_payload);y.value=!1,i("installed",n.component.trim(),ui(l)),fe()}catch(l){const a=l.response?.data;a?.code==="PARAMETER_TARGET_TRANSITIVE"?S.value=a.error||a.message||"Parameter targets a transitive module; install that module directly with this parameter":(S.value=Ee(l),y.value=!1,le())}finally{y.value=!1}}const Ye=Z(()=>{const u=E.value?.graph||[];if(!u.length)return[];const l=new Map,a=[];for(const M of u)if(!M.parent||(M.depth??0)===0)a.push(M);else{const T=l.get(M.parent)||[];T.push(M),l.set(M.parent,T)}const z=[],Q=new Set,ue=(M,T,q,ce)=>{if(Q.has(M.module))return;Q.add(M.module),z.push({node:M,depth:T,last:q,guides:ce});const Je=l.get(M.module)||[];Je.forEach((An,Dn)=>{ue(An,T+1,Dn===Je.length-1,[...ce,!q])})};a.forEach((M,T)=>ue(M,0,T===a.length-1,[]));for(const M of u)Q.has(M.module)||z.push({node:M,depth:M.depth??0,last:!0,guides:[]});return z});function Xe(u){if(!u.installed)return{kind:"new",label:"NEW",title:"Not installed yet — will be added"};const l=de.value[u.module],a=u.version;return l&&a&&l!==a?{kind:"upgrade",label:`UPGRADE ${l} → ${a}`,title:"Installed at a different version — this install changes it"}:u.shared?{kind:"shared",label:"SHARED",title:"Already installed and reused — reached from another installed module"}:{kind:"installed",label:"INSTALLED",title:"Already installed at this version"}}const me=Z(()=>{const u=Ye.value;let l=0,a=0,z=0;for(const Q of u){const ue=Xe(Q.node).kind;ue==="new"?l++:ue==="upgrade"?z++:a++}return{added:l,reused:a,upgraded:z,total:u.length}});return(u,l)=>(r(),W(qt,{to:"body"},[F(H(pn),{visible:t.modelValue,modal:"",draggable:!1,closable:!y.value,"close-on-escape":!y.value,header:`Install ${t.component}`,class:"keeper-install-dialog",style:{width:"600px",maxWidth:"95vw"},"onUpdate:visible":fe},{default:ne(()=>[f("div",Ns,[l[20]||(l[20]=f("p",{class:"text-[11px] mb-3 leading-relaxed",style:{color:"var(--p-text-muted-color)"}}," Installs a component from the hub and applies its registry entries. The plan below resolves the full dependency tree before anything changes. ",-1)),f("label",{for:H(o),class:"form-label"},"Version",8,Us),Ce(f("input",{id:H(o),"onUpdate:modelValue":l[0]||(l[0]=a=>p.value=a),placeholder:"latest",class:"form-input mono",onInput:X,onChange:le},null,40,Ws),[[At,p.value]]),f("label",{for:H(c),class:"form-label mt-3"},"Dependency namespace",8,Gs),Ce(f("input",{id:H(c),"onUpdate:modelValue":l[1]||(l[1]=a=>m.value=a),placeholder:"auto",class:"form-input mono",onInput:On,onChange:le},null,40,Zs),[[At,m.value]]),f("div",Ys,[l[4]||(l[4]=B(" Auto target uses an existing dependency entry or the strongest dependency namespace cluster. ",-1)),St.value?(r(),d("span",Xs,v(St.value),1)):b("",!0)]),f("div",Js,[O.value?(r(),d("span",Qs,"Resolving install plan…")):E.value?(r(),d("span",qs,[B(v(me.value.total)+" module"+v(me.value.total===1?"":"s")+" · ",1),f("span",ea,v(me.value.added)+" new",1),me.value.upgraded?(r(),d(J,{key:0},[l[5]||(l[5]=B(" · ",-1)),f("span",ta,v(me.value.upgraded)+" upgrade",1)],64)):b("",!0),me.value.reused?(r(),d(J,{key:1},[B(" · "+v(me.value.reused)+" reused",1)],64)):b("",!0)])):(r(),d("span",na,"Plan resolves transitive dependencies before install.")),f("div",ia,[kt.value.length?(r(),d("button",{key:0,class:"ghost-sm",type:"button",onClick:$n,disabled:!te.value||O.value||D.value||y.value},v(D.value?"Suggesting…":"Suggest with AI"),9,oa)):b("",!0),f("button",{class:"ghost-sm",type:"button",onClick:le,disabled:O.value||D.value},"Refresh",8,sa)])]),oe.value?(r(),W(qe,{key:0,error:oe.value},{default:ne(()=>[...l[6]||(l[6]=[B(" You can enter values manually.",-1)])]),_:1},8,["error"])):b("",!0),Ze.value?(r(),d("div",aa,[B(" Review "+v(Ze.value)+" AI suggestion"+v(Ze.value===1?"":"s")+" before applying. ",1),f("button",{type:"button",class:"ghost-sm",onClick:l[2]||(l[2]=a=>it(Object.keys(R.value)))},"Accept all")])):b("",!0),Ye.value.length?(r(),d("div",ra,[(r(!0),d(J,null,ae(Ye.value,a=>(r(),d("div",{key:a.node.path||a.node.module,class:"tree-row"},[f("span",la,[(r(!0),d(J,null,ae(a.guides,(z,Q)=>(r(),d("span",{key:Q,class:ee(["tree-guide",{on:z}])},null,2))),128)),a.depth>0?(r(),d("span",ua,v(a.last?"└":"├"),1)):b("",!0)]),f("span",{class:ee(["tree-name mono",{direct:a.node.direct}]),title:a.node.module},v(a.node.module),11,da),f("span",ca,v(a.node.version||a.node.constraint||""),1),a.node.direct?(r(),d("span",pa,"direct")):b("",!0),f("span",{class:ee(["node-badge",Xe(a.node).kind]),title:Xe(a.node).title},v(Xe(a.node).label),11,fa)]))),128))])):b("",!0),Ye.value.length?(r(),d("div",ma,[...l[7]||(l[7]=[f("span",{class:"node-badge new"},"NEW",-1),f("span",{class:"legend-txt"},"added by this install",-1),f("span",{class:"node-badge upgrade"},"UPGRADE",-1),f("span",{class:"legend-txt"},"installed version changes",-1),f("span",{class:"node-badge shared"},"SHARED",-1),f("span",{class:"legend-txt"},"already installed, reused",-1),f("span",{class:"node-badge installed"},"INSTALLED",-1),f("span",{class:"legend-txt"},"present, unchanged",-1)])])):b("",!0),Ue.value.length?(r(),d("div",ha,[f("div",ga,[F(H(se),{icon:"tabler:list-check",class:"w-3.5 h-3.5"}),l[8]||(l[8]=B(" Configuration ",-1)),f("span",va,"("+v(Ue.value.length)+")",1)]),f("div",ya,[(r(!0),d(J,null,ae(Ue.value,a=>(r(),d("label",{key:a.parameter_name||a.name,class:"block"},[f("div",ba,[f("span",wa,v(a.parameter_name||a.name),1),a.required?(r(),d("span",Ca,"required")):b("",!0),a.invalid?(r(),d("span",Sa,"invalid")):b("",!0),a.value_source&&a.value_source!=="empty"?(r(),d("span",Ia,v(a.value_source),1)):b("",!0),a.expected_kind?(r(),d("span",Oa,v(a.expected_kind),1)):b("",!0),a.targets?.length?(r(),d("span",ka,v(a.targets.length)+" target"+v(a.targets.length===1?"":"s"),1)):b("",!0)]),F(Zt,{"model-value":$e(a),requirement:a,placeholder:Ct(a),"onUpdate:modelValue":z=>nt(a,z),onCommit:le,onValidity:z=>wt(a,z)},null,8,["model-value","requirement","placeholder","onUpdate:modelValue","onValidity"]),!H(we)(a.default)&&a.value_source!=="default"?(r(),d("div",xa,[l[9]||(l[9]=B("Package default: ",-1)),f("span",$a,v(H(pe)(a.default)),1)])):b("",!0),a.invalid_reason?(r(),d("div",za,v(a.invalid_reason),1)):b("",!0),F(Yt,{requirement:zt(a),suggestion:R.value[K(a)],onAccept:z=>it([K(a)]),onReject:z=>xt(a),onEdit:z=>$t(a)},null,8,["requirement","suggestion","onAccept","onReject","onEdit"]),a.module?(r(),d("div",La,v(a.module)+v(a.version?"@"+a.version:""),1)):b("",!0),a.description?(r(),d("div",_a,v(a.description),1)):b("",!0)]))),128))])])):b("",!0),We.value.length?(r(),d("div",Pa,[f("div",Ea,[F(H(se),{icon:"tabler:sitemap",class:"w-3.5 h-3.5"}),l[10]||(l[10]=B(" Dependency configuration ",-1)),f("span",Ma,"("+v(We.value.length)+")",1)]),f("div",Aa,[(r(!0),d(J,null,ae(We.value,a=>(r(),d("div",{key:a.parameter_name||a.name,class:ee(["transitive-req",{blocked:xe(a)}])},[f("div",Da,[f("span",Va,v(a.parameter_name||a.name),1),l[11]||(l[11]=f("span",{class:"text-[9px]",style:{color:"var(--p-text-muted-color)"}},"transitive",-1)),xe(a)?(r(),d("span",Ta,"unsatisfied")):a.value_source&&a.value_source!=="empty"?(r(),d("span",Ba,v(a.value_source),1)):b("",!0)]),F(Zt,{"model-value":$e(a),requirement:a,disabled:y.value||O.value||D.value,placeholder:Ct(a),"onUpdate:modelValue":z=>nt(a,z),onCommit:le,onValidity:z=>wt(a,z)},null,8,["model-value","requirement","disabled","placeholder","onUpdate:modelValue","onValidity"]),F(Yt,{requirement:zt(a),suggestion:R.value[K(a)],onAccept:z=>it([K(a)]),onReject:z=>xt(a),onEdit:z=>$t(a)},null,8,["requirement","suggestion","onAccept","onReject","onEdit"]),xe(a)?(r(),d("div",Fa,v(a.invalid_reason||"No value satisfies this requirement."),1)):(r(),d("div",Ra,[l[12]||(l[12]=B(" Applies to ",-1)),f("span",ja,v(a.module),1),l[13]||(l[13]=B(" through its dependency binding. ",-1))])),a.description?(r(),d("div",Ka,v(a.description),1)):b("",!0)],2))),128))])])):b("",!0),E.value&&!O.value&&!x.value.length?(r(),d("div",Ha," No configuration required. ")):b("",!0),f("label",Na,[Ce(f("input",{"onUpdate:modelValue":l[3]||(l[3]=a=>h.value=a),type:"checkbox",onChange:le},null,544),[[Rn,h.value]]),l[14]||(l[14]=B(" Run migrations after install ",-1))]),f("section",Ua,[f("div",Wa,[f("div",Ga,[F(H(se),{icon:"tabler:shield-check",class:"w-3.5 h-3.5"}),l[15]||(l[15]=B(" Security review ",-1))]),f("span",{class:ee(["scan-badge",P.value?"skipped":ot($.value?.overall_status)])},v(P.value?"SKIPPED":$.value?Pt($.value.overall_status):C.value?"RUNNING":"PENDING"),3)]),C.value?(r(),d("div",Za,[F(H(se),{icon:"tabler:loader-2",class:"w-3.5 h-3.5 animate-spin"}),B(" Reviewing "+v(t.component)+" before install ",1)])):$.value?(r(),d("div",Ya,[f("div",Xa,[B(v($.value.overall_summary)+" ",1),f("span",Ja,v($.value.scanned)+"/"+v($.value.total),1)]),st.value.length?(r(),d("div",Qa,[(r(!0),d(J,null,ae(st.value,a=>(r(),d("div",{key:a.module,class:"scan-module"},[f("span",qa,v(a.module),1),f("span",er,v(a.version||""),1),f("span",{class:ee(["scan-mini-badge",ot(a.status)])},v(Pt(a.status)),3)]))),128))])):b("",!0),Et.value.length?(r(),d("div",tr,[(r(!0),d(J,null,ae(Et.value,(a,z)=>(r(),d("div",{key:z,class:ee(["scan-finding",En(a)])},[f("div",nr,[f("span",null,v(a.title),1),f("span",ir,v(a.module_name),1)]),a.location?(r(),d("div",or,v(a.location),1)):b("",!0),a.detail?(r(),d("div",sr,v(a.detail),1)):b("",!0)],2))),128))])):b("",!0)])):P.value?(r(),d("div",ar,[F(H(se),{icon:"tabler:shield-off",class:"w-3.5 h-3.5"}),l[16]||(l[16]=B(" Install will continue without a security review. ",-1))])):(r(),d("div",rr,[F(H(se),{icon:"tabler:shield-question",class:"w-3.5 h-3.5"}),l[17]||(l[17]=B(" Choose a security review path before installing. ",-1))])),I.value?(r(),W(qe,{key:4,error:I.value},null,8,["error"])):b("",!0),f("div",lr,[f("button",{class:"scan-btn primary",type:"button",onClick:Ln,disabled:C.value||y.value||O.value},[F(H(se),{icon:C.value?"tabler:loader-2":"tabler:shield-search",class:ee(["w-3.5 h-3.5",{"animate-spin":C.value}])},null,8,["icon","class"]),B(" "+v($.value?"Run again":"Run scan"),1)],8,ur),f("button",{class:"scan-btn secondary",type:"button",onClick:_n,disabled:C.value||y.value},[F(H(se),{icon:"tabler:player-skip-forward",class:"w-3.5 h-3.5"}),l[18]||(l[18]=B(" Skip ",-1))],8,dr)])]),be.value.length?(r(),d("div",cr,v(be.value.length)+" dependency requirement"+v(be.value.length===1?" is":"s are")+" unsatisfied. Choose a compatible value before installing. ",1)):b("",!0),L.value?(r(),W(qe,{key:8,error:L.value},null,8,["error"])):b("",!0),S.value?(r(),W(qe,{key:9,error:S.value},null,8,["error"])):b("",!0),f("div",pr,[f("button",{class:"dialog-btn cancel",onClick:fe,disabled:y.value},"Cancel",8,fr),f("button",{class:"dialog-btn proceed",onClick:Mn,disabled:_t.value},[y.value?(r(),W(H(se),{key:0,icon:"tabler:loader-2",class:"w-3 h-3 animate-spin"})):b("",!0),l[19]||(l[19]=B(" Install ",-1))],8,mr)])])]),_:1},8,["visible","closable","close-on-escape","header"])]))}}),Er=ln(hr,[["__scopeId","data-v-a52d1d39"]]),gr={class:"install-warnings mx-4 mt-2 px-3 py-2 rounded text-[11px] flex items-start gap-2 bg-warn-500/15",role:"alert",style:{color:"var(--p-text-color)"}},vr={class:"flex-1"},yr={class:"mt-1 list-disc pl-4"},br={key:0,class:"font-mono"},Mr=Ke({__name:"HubInstallWarnings",props:{component:{},warnings:{}},emits:["dismiss"],setup(t,{emit:e}){const n=e;return(i,s)=>(r(),d("div",gr,[F(H(se),{icon:"tabler:alert-triangle",class:"w-3.5 h-3.5 shrink-0 mt-px"}),f("div",vr,[f("div",null,"Installed "+v(t.component)+", but a post-install step failed. Permissions or other derived state may be out of date.",1),f("ul",yr,[(r(!0),d(J,null,ae(t.warnings,(o,c)=>(r(),d("li",{key:c},[o.observer?(r(),d("span",br,v(o.observer)+": ",1)):b("",!0),B(v(o.message),1)]))),128))])]),f("button",{"aria-label":"Dismiss",onClick:s[0]||(s[0]=o=>n("dismiss")),style:{color:"var(--p-text-muted-color)"}},[F(H(se),{icon:"tabler:x",class:"w-3 h-3"})])]))}});export{Er as H,Mr as _,kr as a,Lr as b,_r as c,Pr as d,zr as g,$r as h,li as l,Or as p,xr as r,Ir as u};
