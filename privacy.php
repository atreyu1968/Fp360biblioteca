<?php
declare(strict_types=1);
// Shared privacy configuration for the public notice and incoming uploads.
const PRIVACY_FIELDS = [
 'responsable'=>'Responsable',
 'contacto'=>'Contacto para privacidad y retirada de recursos',
 'finalidades_base'=>'Finalidades y base jurídica',
 'conservacion'=>'Plazos de conservación',
 'destinatarios'=>'Destinatarios y encargados del tratamiento',
 'derechos'=>'Ejercicio de derechos y reclamaciones',
];
function privacyConfig(): array {
 $path=getenv('FP360_PRIVACY_CONFIG')?:'/etc/fp360-biblioteca/privacy.json';
 if(!is_file($path)||!is_readable($path))return [];
 $raw=@file_get_contents($path,false,null,0,16385);
 if(!is_string($raw)||strlen($raw)>16384)return [];
 $value=json_decode($raw,true,32);
 return is_array($value)?$value:[];
}
function privacyReady(?array $config=null): bool {
 $config??=privacyConfig();
 if(($config['aprobado']??false)!==true)return false;
 foreach(PRIVACY_FIELDS as $k=>$label){
  if(!is_string($config[$k]??null)||trim($config[$k])==='')return false;
 }
 return true;
}
function requirePrivacyReady(): void {
 if(!privacyReady())throw new InvalidArgumentException('Las aportaciones están temporalmente deshabilitadas hasta que se apruebe el aviso de privacidad.');
}
