import { ApplicationConfig } from '@angular/core';
import { provideRouter } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';

import { routes } from './app.routes';
import { mockInterceptor } from './mock.interceptor'; // Importa o interceptor de mock (ajuste o caminho conforme necessário)

export const appConfig: ApplicationConfig = {
  providers: [provideRouter(routes), provideHttpClient(withInterceptors([mockInterceptor]))]
};
