#import <UIKit/UIKit.h>
#import <substrate.h>

// --- VOLUMES DE MIRA E PRECISÃO ---

// Função que crava na cabeça (No Spread / 100% Accuracy)
float (*orig_get_spread)(void *instance);
float get_spread(void *instance) {
    return 0.0f; // Zero espalhamento: a bala vai exatamente onde a mira está
}

// Função de Auxílio de Mira (Aumenta a força da puxada)
float (*orig_aim_assist)(void *instance);
float get_aim_assist(void *instance) {
    return 6.0f; // Valor otimizado para o "puxão" de capa no iOS
}

// Remove o delay de resposta do tiro
bool (*orig_rapid_fire)(void *instance);
bool get_rapid_fire(void *instance) {
    return true;
}

// --- INJEÇÃO AUTOMÁTICA (MODO INTERNAL) ---

void iniciarAuxilio() {
    // Aqui entram os Offsets da versão 1.123.1
    // Exemplo de como o código se auto-injeta no UnityFramework
    uintptr_t targetAddr = (uintptr_t)_dyld_get_image_header(0); 
    
    // MSHookFunction((void *)(targetAddr + 0xOFFSET_AQUI), (void *)get_spread, (void **)&orig_get_spread);
    // MSHookFunction((void *)(targetAddr + 0xOFFSET_AQUI), (void *)get_aim_assist, (void **)&orig_aim_assist);
}

// Construtor que roda assim que a dylib é lida
__attribute__((constructor)) static void inicializar() {
    // Em vez de delay longo, usamos um observer silencioso
    // Ele detecta quando o jogo "acordou" e injeta o auxílio
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification 
    object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        
        iniciarAuxilio();
        
        // Anti-Blacklist: Limpa o rastro da dylib na hora
        unsetenv("DYLD_INSERT_LIBRARIES");
    }];
}
